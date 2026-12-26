KERNEL_FLAGS := -O2 -mcmodel=kernel -mno-red-zone -mgeneral-regs-only -fno-pic

# LIVEPATCH=1 builds a kernel whose AML methods can be replaced at run time
# (see LIVEPATCH.md). Method implementations stay weak and out of line, each
# starts with a 5-byte NOP, every function gets its own section so a single
# method can be extracted, and the image carries a patch arena and build ID.
LIVEPATCH ?= 0
comma := ,
livepatch_on := $(filter 1,$(LIVEPATCH))
AAC_LIVEPATCH_FLAGS := $(if $(livepatch_on),--emit-layout $(BUILD)/layout.txt)
OPT_PUBLIC_API := aml_context_create_with_host,aml_context_fork,aml_unlocked_enter,aml_unlocked_leave,aml_collection_skips,aml_KERN,aml_SSTP,aml_interrupt_BRKP$(if $(livepatch_on),$(comma)aml.impl.*)
AML_CODEGEN_FLAGS := $(KERNEL_FLAGS)$(if $(livepatch_on), -ffunction-sections -fdata-sections) -Xclang -disable-llvm-passes
LD_LIVEPATCH_FLAGS := $(if $(livepatch_on),--build-id=sha1)
LIVEPATCH_OBJECTS := $(BUILD)/livepatch.o $(if $(livepatch_on),$(BUILD)/livepatch-arena.o)
BOOT_FLAGS := $(KERNEL_FLAGS) -std=c17 -ffreestanding -fno-stack-protector -Wall -Wextra -Werror

$(BUILD):
	mkdir -p $@

# The vDSO, linked as a shared object and embedded in the AML as a buffer.
VDSO_FLAGS := -O2 -fPIC -fasynchronous-unwind-tables -ffreestanding -fno-builtin -fno-stack-protector -fcf-protection=none -Wall -Wextra -Werror

$(BUILD)/vdso.o: kernel/vdso.c kernel/build.mk | $(BUILD)
	$(CLANG) $(VDSO_FLAGS) -c $< -o $@

$(BUILD)/vdso.so: $(BUILD)/vdso.o kernel/vdso.lds kernel/vdso.map
	$(LLD) -shared -T kernel/vdso.lds --version-script=kernel/vdso.map --hash-style=both \
		--eh-frame-hdr -soname=linux-vdso.so.1 -z max-page-size=4096 -z norelro -s $< -o $@

$(BUILD)/vdso.asl: $(BUILD)/vdso.so scripts/bin2asl.py
	$(PYTHON) scripts/bin2asl.py VDSO $< $@

$(BUILD)/kernel.aml: kernel/kernel.asl $(filter-out kernel/kernel.asl,$(wildcard kernel/*.asl)) $(BUILD)/vdso.asl | $(BUILD)
	$(IASL) -I kernel -I $(BUILD) -p $(basename $@) $<

copy-aml: $(BUILD)/kernel.aml
	cp -- "$<" ./kernel.aml

# Target CPU for the AML kernel. Generated code inherits the runtime's target
# attributes, so the choice reaches the code through amlaot, not the final
# compile. The guest runs under KVM with -cpu host; x86-64-v3 adds BMI1/2,
# LZCNT, and POPCNT, and the general-registers-only flags keep SIMD out.
AML_MARCH ?= x86-64-v3

# The AML pipeline's flags, also written to the livepatch bundle so the guest
# tool compiles patches exactly as the running kernel was compiled.
AAC_FLAGS := --emit-llvm --freestanding $(if $(livepatch_on),--patchable)
AML_RUNTIME_CFLAGS := $(if $(AML_MARCH),-march=$(AML_MARCH))
OPT_FLAGS := -force-attribute=noredzone '-internalize-public-api-list=$(OPT_PUBLIC_API)' \
	'-passes=forceattrs,internalize,always-inline,default<O2>,globaldce,verify'

# Rebuild everything LIVEPATCH affects when it changes for this BUILD.
$(BUILD)/livepatch.config: kernel-build-force | $(BUILD)
	@printf '%s\n' "$(livepatch_on)" > "$@.tmp"
	@if cmp -s "$@.tmp" "$@"; then rm -f "$@.tmp"; else mv -f "$@.tmp" "$@"; fi

$(BUILD)/linked.ll $(if $(livepatch_on),$(BUILD)/layout.txt) &: $(BUILD)/kernel.aml kernel/intrinsics.def kernel/build.mk $(BUILD)/livepatch.config ../Cargo.toml ../Cargo.lock $(wildcard ../src/*) | $(BUILD)
	AMLAOT_CLANG="$(CLANG)" AMLAOT_RUNTIME_CFLAGS="$(AML_RUNTIME_CFLAGS)" cargo run --locked --manifest-path ../Cargo.toml -- $(AAC_FLAGS) $(AAC_LIVEPATCH_FLAGS) --intrinsics kernel/intrinsics.def $< > $(BUILD)/linked.ll

$(BUILD)/kernel.bc: $(BUILD)/linked.ll kernel/build.mk $(BUILD)/livepatch.config
	$(OPT) $(OPT_FLAGS) $< -o $@

# kernel.bc is already optimized; run only code generation here.
$(BUILD)/aml.o: $(BUILD)/kernel.bc kernel/build.mk $(BUILD)/livepatch.config
	$(CLANG) $(AML_CODEGEN_FLAGS) -c $< -o $@

$(BUILD)/boot.o: kernel/boot.c ../src/runtime.h kernel/build.mk | $(BUILD)
	$(CLANG) $(BOOT_FLAGS) -c $< -o $@

$(BUILD)/early-memory.o: kernel/early-memory.c kernel/build.mk | $(BUILD)
	$(CLANG) $(BOOT_FLAGS) -c $< -o $@

$(BUILD)/x86.o: kernel/x86.S kernel/build.mk | $(BUILD)
	$(CLANG) $(KERNEL_FLAGS) -c $< -o $@

INITRAMFS_FILES := $(if $(INITRAMFS_FSTAB),,$(wildcard initramfs/*) $(call guest_bins,$(BUILD)/ls $(BOOT_ELF))) $(INITRAMFS_EXTRA)

$(BUILD)/initramfs.img: scripts/pack-initramfs.py initramfs $(foreach spec,$(INITRAMFS_FILES),$(lastword $(subst =, ,$(spec)))) $(INITRAMFS_FSTAB) $(if $(INITRAMFS_FSTAB),config/hosts config/resolv.conf) $(INITRAMFS_FONT) $(BUILD)/initramfs.inputs config/os-release kernel/build.mk | $(BUILD)
	$(PYTHON) $< $@ $(INITRAMFS_FILES) etc/os-release=config/os-release $(if $(INITRAMFS_FSTAB),etc/fstab=$(INITRAMFS_FSTAB) etc/hosts=config/hosts etc/resolv.conf=config/resolv.conf) $(if $(INITRAMFS_FONT),fonts/dwm-font.ttf=$(INITRAMFS_FONT))

$(BUILD)/initramfs.o: kernel/embed-initramfs.S $(BUILD)/initramfs.img kernel/build.mk
	$(CLANG) $(KERNEL_FLAGS) -DINITRAMFS_IMAGE='"$(BUILD)/initramfs.img"' -c $< -o $@

# The C side (procfs interface, validation) is linked either way; with
# LIVEPATCH=0 it only reports that livepatching is absent.
$(BUILD)/livepatch.o: kernel/livepatch.c kernel/build.mk $(BUILD)/livepatch.config | $(BUILD)
	$(CLANG) $(BOOT_FLAGS) -DLIVEPATCH=$(if $(livepatch_on),1,0) -c $< -o $@

$(BUILD)/livepatch-arena.o: kernel/livepatch.S $(BUILD)/layout.txt kernel/build.mk
	$(CLANG) $(KERNEL_FLAGS) -DLIVEPATCH_LAYOUT_HASH='"'"$$(sha256sum $(BUILD)/layout.txt | cut -d' ' -f1)"'"' -c $< -o $@

$(BUILD)/kernel.elf: $(BUILD)/boot.o $(BUILD)/early-memory.o $(BUILD)/aml.o $(BUILD)/x86.o $(BUILD)/initramfs.o $(LIVEPATCH_OBJECTS) kernel/link.ld $(BUILD)/livepatch.config
	$(LLD) -static -T kernel/link.ld $(LD_LIVEPATCH_FLAGS) $(filter %.o,$^) -o $@

.PHONY: kernel-build-force
$(BUILD)/initramfs.inputs: kernel-build-force | $(BUILD)
	@printf '%s\n' "$(INITRAMFS_FILES)" "$(INITRAMFS_FSTAB)" "$(INITRAMFS_FONT)" > "$@.tmp"
	@if cmp -s "$@.tmp" "$@"; then rm -f "$@.tmp"; else mv -f "$@.tmp" "$@"; fi

# The livepatch bundle (LIVEPATCH.md §4), installed in the desktop image as
# /usr/lib/livepatch: the guest `livepatch` tool, the running kernel, its AML
# object and slot map, the flags that built them, and the kernel source.
ifneq ($(livepatch_on),)
$(BUILD)/livepatch.stamp: $(BUILD)/kernel.elf $(BUILD)/aml.o $(BUILD)/layout.txt $(BUILD)/vdso.asl \
		scripts/livepatch.py scripts/livepatch-README $(wildcard kernel/*) kernel/build.mk
	rm -rf "$(BUILD)/livepatch"
	mkdir -p "$(BUILD)/livepatch/src" "$(BUILD)/livepatch/gen"
	cp $(BUILD)/kernel.elf $(BUILD)/aml.o $(BUILD)/layout.txt scripts/livepatch.py "$(BUILD)/livepatch/"
	cp scripts/livepatch-README "$(BUILD)/livepatch/README"
	cp kernel/* "$(BUILD)/livepatch/src/"
	cp $(BUILD)/vdso.asl "$(BUILD)/livepatch/gen/"
	{ printf '%s\n' '# Flags that built kernel.elf; read by livepatch.py with shlex.'; \
	  printf 'aac %s\n' "$(AAC_FLAGS)"; \
	  printf 'runtime-cflags %s\n' "$(AML_RUNTIME_CFLAGS)"; \
	  printf 'opt %s\n' "$(OPT_FLAGS)"; \
	  printf 'codegen %s\n' "$(AML_CODEGEN_FLAGS)"; } > "$(BUILD)/livepatch/flags"
	touch $@
endif
