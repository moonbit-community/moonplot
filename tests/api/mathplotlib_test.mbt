///|
test "point and bounds constructors" {
  let p = @moonplot.point(1.5, -2.0)
  assert_true(p.x() == 1.5)
  assert_true(p.y() == -2.0)
  let limits = @moonplot.bounds(-1.0, 2.0, -3.0, 4.0)
  ignore(limits)
}

///|
test "line plot renders svg" {
  let fig = @moonplot.figure(width=320, height=240)
  fig.set_title("A <line>")
  fig.plot([0.0, 1.0, 2.0], [0.0, 1.0, 0.0])
  let svg = fig.to_svg()
  assert_true(svg.has_prefix("<svg"))
  assert_true(svg.contains("polyline"))
  assert_true(svg.contains("A &lt;line&gt;"))
}

///|
test "scatter and bars render" {
  let fig = @moonplot.figure(width=320, height=240)
  fig.scatter([@moonplot.point(0.0, 1.0), @moonplot.point(1.0, 2.0)])
  fig.bar([@moonplot.point(0.0, 1.0), @moonplot.point(1.0, 3.0)])
  let svg = fig.to_svg()
  assert_true(svg.contains("circle"))
  assert_true(svg.contains("<rect"))
}

///|
test "non-finite line samples split the path" {
  let fig = @moonplot.figure(width=320, height=240)
  fig.line([
    @moonplot.point(0.0, 0.0),
    @moonplot.point(1.0 / 0.0, 1.0),
    @moonplot.point(2.0, 2.0),
  ])
  let svg = fig.to_svg()
  assert_true(!svg.contains("nan"))
  assert_true(!svg.contains("inf"))
  assert_true(svg.contains("<polyline"))
}

///|
test "explicit bounds preserve direction and edges" {
  let fig = @moonplot.figure(width=200, height=200)
  fig.set_bounds(@moonplot.bounds(10.0, 0.0, 20.0, 0.0))
  fig.line([@moonplot.point(10.0, 0.0), @moonplot.point(0.0, 20.0)])
  let svg = fig.to_svg()
  assert_true(svg.contains("points=\"56,56 144,144\""))
}

///|
test "plot rejects mismatched arrays" {
  try @moonplot.plot_svg([0.0, 1.0], [2.0]) catch {
    @moonplot.DataError::LengthMismatch(expected~, actual~) => {
      assert_eq(expected, 2)
      assert_eq(actual, 1)
    }
    @moonplot.DataError::NonFiniteLimit(_) => fail("unexpected limit error")
    @moonplot.DataError::InvalidErrorBar(_) =>
      fail("unexpected error bar error")
    @moonplot.DataError::InvalidBins => fail("unexpected histogram error")
    @moonplot.DataError::InvalidImage(_) => fail("unexpected image error")
    @moonplot.DataError::InvalidPie(_) => fail("unexpected pie error")
    @moonplot.DataError::InvalidBoxPlot(_) =>
      fail("unexpected boxplot error")
    @moonplot.DataError::InvalidQuiver(_) => fail("unexpected quiver error")
    @moonplot.DataError::InvalidViolin(_) => fail("unexpected violin error")
    @moonplot.DataError::InvalidContour(_) =>
      fail("unexpected contour error")
    @moonplot.DataError::InvalidAnnotation(_) =>
      fail("unexpected annotation error")
    @moonplot.DataError::InvalidReference(_) =>
      fail("unexpected reference error")
    @moonplot.DataError::InvalidStreamplot(_) =>
      fail("unexpected streamplot error")
    @moonplot.DataError::InvalidStatistics(_) =>
      fail("unexpected statistics error")
    @moonplot.DataError::InvalidTicks(_) => fail("unexpected tick error")
    @moonplot.DataError::InvalidCollection(_) =>
      fail("unexpected collection error")
  } noraise {
    _ => fail("expected a length mismatch")
  }
}

///|
test "extended artists render through the scene backend" {
  let fig = @moonplot.figure(width=320, height=240)
  try! fig.fill_between([0.0, 1.0, 2.0], [0.0, 0.5, 0.0], [1.0, 1.5, 1.0])
  try! fig.barh([0.0, 1.0], [2.0, 1.0])
  fig.axhline(0.5)
  fig.axvline(1.0)
  fig.text(1.0, 1.0, "label <x>")
  let svg = fig.to_svg()
  assert_true(svg.contains("<polygon"))
  assert_true(svg.contains("<rect"))
  assert_true(svg.contains("label &lt;x&gt;"))
}
