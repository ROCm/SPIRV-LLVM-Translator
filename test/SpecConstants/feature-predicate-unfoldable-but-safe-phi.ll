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

define spir_func i32 @f(i32 %n) addrspace(4) {
entry:
  %0 = call addrspace(4) i1 @llvm.spv.named.boolean.spec.constant(i32 -1, i1 false, metadata !18)
  br i1 %0, label %A, label %B
A:
  %1 = call addrspace(4) i1 @llvm.spv.named.boolean.spec.constant(i32 -1, i1 false, metadata !19)
  %s = select i1 %1, i32 1, i32 2
  br label %join
B:
  %c = icmp sgt i32 %n, 0
  br i1 %c, label %C1, label %C2
C1:
  br label %join
C2:
  br label %join
join:
; CHECK: %p = phi i32 [ 8, %C2 ], [ 7, %C1 ]
; GFX90A: %p = phi i32 [ 8, %C2 ], [ 7, %C1 ]
; GFX942: ret i32 2
  %p = phi i32 [ %s, %A ], [ 7, %C1 ], [ 8, %C2 ]
  ret i32 %p
}

declare i1 @llvm.spv.named.boolean.spec.constant(i32 immarg, i1 immarg, metadata) addrspace(4)

!18 = !{!"is.gfx942"}
!19 = !{!"is.gfx90a"}
