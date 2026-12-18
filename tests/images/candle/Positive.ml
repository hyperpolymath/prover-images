(* SPDX-License-Identifier: MPL-2.0 *)
let x = Kernel.mk_var ("x", Kernel.mk_vartype "A");;
Kernel.print_thm (Kernel.REFL x);;
