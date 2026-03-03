# Feature Specification: Safe Area

## Overview

The Browser's content should respect the device's safe area insets to ensure that important UI elements are not obscured by hardware features (e.g., notch, home indicator) or system UI (e.g., status bar). This is particularly important for the WKWebView, which should adjust its layout to fit within the safe area, providing a consistent and visually appealing experience across different devices.

## Feature Requirements
1. The WKWebView should be constrained to the safe area of the device, ensuring that web content is not obscured by any hardware features or system UI elements.
2. The Swipe Menu should also respect the safe area insets, ensuring that menu items are fully visible and accessible, regardless of the device's screen layout.
3. The layout should dynamically adjust when the device orientation changes (e.g., from portrait to landscape) to maintain proper safe area constraints.
4. The implementation should be tested on various devices with different safe area configurations (e.g., iPhone with a notch, iPhone with a home indicator) to ensure consistent behavior.