func check(_ ok: Bool, _ what: String, line: UInt = #line) { precondition(ok, "line \(line): \(what)") }

var d = DoubleTap()
func tap(_ t: Double, hold: Double = 0.08, input: UInt32 = 0) -> Bool { d.press(at: t, input: input); return d.release(at: t + hold, input: input) }
check(!tap(1) && tap(1.2), "double tap")
check(!tap(1.4), "a third tap starts over")
check(!tap(3), "too slow a gap")
check(!tap(5, hold: 0.5) && !tap(5.6), "a long hold is not a tap")
d.cancel()
check(!tap(7) && !tap(7.2, input: 1), "a key in the second press (Cmd+V)")
check(!tap(9, input: 1) && !tap(9.2, input: 2), "typing between taps")
check(!tap(11, input: 2), "first"); d.cancel(); check(!tap(11.2, input: 2), "another modifier cancels")
print("double tap tests passed")
