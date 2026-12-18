(* SPDX-License-Identifier: MPL-2.0 *)
datavtype ticket = Ticket of ()
fun consume (t: ticket): void = let val+ ~Ticket () = t in () end
