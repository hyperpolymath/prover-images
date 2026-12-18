(* SPDX-License-Identifier: MPL-2.0 *)
let x = Kernel.mk_var ("x", Kernel.mk_vartype "A");;
let y = Kernel.mk_var ("y", Kernel.mk_vartype "A");;
let rejected = try Kernel.print_thm (Kernel.TRANS (Kernel.REFL x) (Kernel.REFL y)); false with Failure "TRANS" -> true;;
