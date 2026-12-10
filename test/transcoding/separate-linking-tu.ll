; RUN: llvm-spirv %s -o %t.spv
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r --spirv-target-env=CL2.0 --spirv-target-triple=amdgcn-amd-amdhsa %t.spv -o %t.rev.bc
; RUN: llvm-dis %t.rev.bc -o - | FileCheck %s
;
; This checks that for AMDGCNSPIRV we retain the IR signature through
; transcoding, even when dealing with functions whose mangled name superficially
; looks like that of an OCL builtin.
target triple = "spirv64-amd-amdhsa"
%Vec3 = type { float, float, float }

; CHECK: declare %Vec3 @_Z6libVec4Vec3(float, float, float)
declare spir_func %Vec3 @_Z6libVec4Vec3(float, float, float)

define spir_func float @caller(float %x, float %y, float %z) {
entry:
; CHECK: call %Vec3 @_Z6libVec4Vec3(float %x, float %y, float %z)
  %0 = call spir_func %Vec3 @_Z6libVec4Vec3(float %x, float %y, float %z)
  %1 = extractvalue %Vec3 %0, 0
  ret float %1
}