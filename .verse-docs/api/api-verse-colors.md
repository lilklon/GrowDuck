# /Verse.org/Colors - Colors Module

**Import:** `using { /Verse.org/Colors }`

## Classes and Structs

### `color`
Represents colors as RGB triples in the ACES 2065-1 color space with linear component values (gamma = 1.0).

### `color_alpha`
Represents colors as ACES 2065-1 RGB with an alpha channel. Treats color and alpha as separate concepts.
- Alpha range: 0.0 (transparent) to 1.0 (opaque)
- Values are stored as unopinionated floats; color values are not premultiplied.

---

## Arithmetic Operators

| Function | Description |
|----------|-------------|
| `operator'+'(Left:color, Right:color):color` | Component-wise sum |
| `operator'-'(Left:color, Right:color):color` | Component-wise difference |
| `operator'*'(Left:color, Right:color):color` | Component-wise product |
| `operator'*'(Color:color, Scalar:float):color` | Scalar multiplication |
| `operator'*'(Scalar:float, Color:color):color` | Scalar multiplication |
| `operator'/'(Color:color, Scalar:float):color` | Division by scalar |

---

## Color Space Conversion Functions

### From sRGB
| Function | Description |
|----------|-------------|
| `MakeColorFromSRGB(R:float, G:float, B:float):color` | Create ACES 2065-1 color from sRGB components (0.0-1.0 range) |
| `MakeColorFromSRGBValues(R:int, G:int, B:int):color` | Create color from integer sRGB values (0-255 range) |

### To sRGB
| Function | Description |
|----------|-------------|
| `MakeSRGBFromColor(Color:color):tuple(float, float, float)` | Convert ACES 2065-1 color to sRGB tuple |

### From Hex
| Function | Description |
|----------|-------------|
| `MakeColorFromHex(Hex:string):color` | Create color from CSS-style hex string (RGB, RRGGBB, or RRGGBBAA formats); invalid strings return black |

### From HSV
| Function | Description |
|----------|-------------|
| `MakeColorFromHSV(H:float, S:float, V:float):color` | Create color from HSV (Hue: 0-360, Saturation: 0-1.0, Value: 0-1.0) |
| `MakeHSVFromColor(Color:color):tuple(float, float, float)` | Convert ACES 2065-1 color to HSV tuple |

### From Temperature
| Function | Description |
|----------|-------------|
| `MakeColorFromTemperature(Kelvin:float):color` | Create color from blackbody radiator temperature in Kelvin (clamped >= 0) |

---

## Alpha Operations

| Function | Description |
|----------|-------------|
| `MakeColorAlpha(R:float, G:float, B:float, A:float):color_alpha` | Create color_alpha from R, G, B, A components |
| `Over(CA1:color_alpha, CA2:color_alpha)<decides>:color_alpha` | Blend non-premultiplied color_alpha values (CA1 over CA2); fails if both alphas = 0.0 |

---

## Sub-module: NamedColors

**Import:** `using { /Verse.org/Colors/NamedColors }`

Color presets from CSS Color Module 3 Extended color keywords. Provides 147 predefined color constants:

AliceBlue, AntiqueWhite, Aqua, Aquamarine, Azure, Beige, Bisque, Black, BlanchedAlmond, Blue, BlueViolet, Brown, Burlywood, CadetBlue, Chartreuse, Chocolate, Coral, CornflowerBlue, Cornsilk, Crimson, Cyan, DarkBlue, DarkCyan, DarkGoldenrod, DarkGray, DarkGreen, DarkGrey, DarkKhaki, DarkMagenta, DarkOliveGreen, DarkOrange, DarkOrchid, DarkRed, DarkSalmon, DarkSeaGreen, DarkSlateBlue, DarkSlateGray, DarkSlateGrey, DarkTurquoise, DarkViolet, DeepPink, DeepSkyBlue, DimGray, DimGrey, DodgerBlue, Firebrick, FloralWhite, ForestGreen, Fuchsia, Gainsboro, GhostWhite, Gold, Goldenrod, Gray, Green, GreenYellow, Grey, Honeydew, Hotpink, IndianRed, Indigo, Ivory, Khaki, Lavender, LavenderBlush, LawnGreen, LemonChiffon, LightBlue, LightCoral, LightCyan, LightGoldenrodYellow, LightGray, LightGreen, LightGrey, LightPink, LightSalmon, LightSeaGreen, LightSkyBlue, LightSlateGray, LightSlateGrey, LightSteelBlue, LightYellow, Lime, LimeGreen, Linen, Magenta, Maroon, MediumAquamarine, MediumBlue, MediumOrchid, MediumPurple, MediumSeaGreen, MediumSlateBlue, MediumSpringGreen, MediumTurquoise, MediumVioletRed, MidnightBlue, MintCream, MistyRose, Moccasin, NavajoWhite, Navy, OldLace, Olive, OliveDrab, Orange, OrangeRed, Orchid, PaleGoldenrod, PaleGreen, PaleTurquoise, PaleVioletred, PapayaWhip, PeachPuff, Peru, Pink, Plum, PowderBlue, Purple, Red, RosyBrown, RoyalBlue, SaddleBrown, Salmon, SandyBrown, SeaGreen, SeaShell, Sienna, Silver, SkyBlue, SlateBlue, SlateGray, SlateGrey, Snow, SpringGreen, SteelBlue, Tan, Teal, Thistle, Tomato, Turquoise, Violet, Wheat, White, WhiteSmoke, Yellow, YellowGreen
