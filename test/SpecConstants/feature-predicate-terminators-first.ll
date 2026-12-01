; RUN: llvm-spirv %s -o %t.spv
; RUN: llvm-spirv --spirv-target-env=CL2.0 --spirv-target-triple=amdgcn-amd-amdhsa -r %t.spv -o %t.rev.bc
; RUN: llvm-spirv --spirv-target-env=CL2.0 --spirv-target-triple=amdgcn-amd-amdhsa --spirv-amdgcn-offload-arch=gfx90a -r %t.spv -o %t.rev.gfx90a.bc
; RUN: llvm-spirv --spirv-target-env=CL2.0 --spirv-target-triple=amdgcn-amd-amdhsa --spirv-amdgcn-offload-arch=gfx942 -r %t.spv -o %t.rev.gfx942.bc
; RUN: llvm-dis < %t.rev.bc | FileCheck %s
; RUN: llvm-dis < %t.rev.gfx90a.bc | FileCheck --check-prefix=GFX90A %s
; RUN: llvm-dis < %t.rev.gfx942.bc | FileCheck --check-prefix=GFX942 %s
; RUN: spirv-val %t.spv
target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n32:64-S32-G1-P4-A0"
target triple = "spirv64-amd-amdhsa"

define spir_func i32 @g() addrspace(4) {
entry:
  %0 = call addrspace(4) i1 @llvm.spv.named.boolean.spec.constant(i32 -1, i1 false, metadata !18)
  %a = select i1 %0, i32 1, i32 2
  %1 = call addrspace(4) i1 @llvm.spv.named.boolean.spec.constant(i32 -1, i1 false, metadata !19)
  %b = select i1 %1, i1 true, i1 false
  br i1 %b, label %join, label %other
other:
  br label %join
join:
  %p = phi i32 [ %a, %entry ], [ 7, %other ]
  ; CHECK: ret i32 7
  ; GFX90A: ret i32 2
  ; GFX942: ret i32 7
  ret i32 %p
}

declare i1 @llvm.spv.named.boolean.spec.constant(i32 immarg, i1 immarg, metadata) addrspace(4)

!18 = !{!"is.gfx942"}
!19 = !{!"is.gfx90a"}
