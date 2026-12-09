///|
/// Exact error of `a * b` (Dekker two-product): `a * b == p + err` exactly.
fn js_two_product_err(a : Double, b : Double, p : Double) -> Double {
  let split = fn(x : Double) -> (Double, Double) {
    let c = 134217729.0 * x
    let hi = c - (c - x)
    (hi, x - hi)
  }
  let (ahi, alo) = split(a)
  let (bhi, blo) = split(b)
  ahi * bhi - p + ahi * blo + alo * bhi + alo * blo
}

///|
/// JS `Number.prototype.toFixed(digits)` for `|x| < 1e15` and `digits <= 15`.
///
/// CSS-side read-outs are formatted by `toFixed`, which rounds the *exact*
/// binary value (4.55 is 4.5499…, so `(4.55).toFixed(1) == "4.5"`); a plain
/// `(x * 10).round()` sees the already-rounded product 45.5 and says "4.6".
/// The product is therefore kept exact (`hi + lo`) to break ties like JS.
fn js_to_fixed(x : Double, digits : Int32) -> String {
  let neg = x < 0.0
  let a = x.abs()
  let mut scale = 1.0
  for _ in 0..<digits {
    scale = scale * 10.0
  }
  let hi = a * scale
  let lo = js_two_product_err(a, scale, hi)
  let fl = hi.floor()
  let d = hi - fl
  let up = if d > 0.5 {
    true
  } else if d < 0.5 {
    // `hi` is an integer but the exact product sits just below it.
    false
  } else {
    lo >= 0.0
  }
  let mut n = fl.to_int64()
  if up {
    n = n + 1L
  }
  if d == 0.0 && lo < 0.0 {
    // Exact product is fl - tiny: fl is still the closest integer.
    n = fl.to_int64()
  }
  let sc = scale.to_int64()
  let whole = n / sc
  let mut frac = (n % sc).to_string()
  while frac.length() < digits {
    frac = "0" + frac
  }
  let sign = if neg { "-" } else { "" }
  if digits > 0 {
    "\{sign}\{whole}.\{frac}"
  } else {
    "\{sign}\{whole}"
  }
}

///|
test "js_to_fixed matches Number.prototype.toFixed" {
  let cases : Array[(Double, Int32, String)] = [
    (4.55, 1, "4.5"),
    (3.05, 1, "3.0"),
    (1.005, 2, "1.00"),
    (0.5, 0, "1"),
    (2.5, 0, "3"),
    (-2.5, 0, "-3"),
    (1.45, 1, "1.4"),
    (8.345, 2, "8.35"),
    (4.5497, 1, "4.5"),
    (0.04, 1, "0.0"),
    (-0.04, 1, "-0.0"),
    (13.0, 1, "13.0"),
    (9.96, 1, "10.0"),
    (123.456, 2, "123.46"),
    (0.125, 2, "0.13"),
    (1.0e-7, 3, "0.000"),
  ]
  for c in cases {
    let (x, d, want) = c
    assert_eq(js_to_fixed(x, d), want)
  }
}
