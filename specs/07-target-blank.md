# Feature Specification: Target Blank

## Overview

When the user navigates a link with the target="_blank" attribute, the navigation should open in a new tab

## Feature Requirements

1. When the user navigates a link with the target="_blank" attribute, the navigation should open in a new tab
2. The new tab should shown after the tab which initiated the navigation in the tab overview
3. When a tab is created by a target="_blank" navigation, the "back" action in the swipe menu should navigate back to the originating page, rather than closing the tab. This allows users to easily return to the original content without losing their place in the tab overview.
4. Otherwise, the new tab should behave like any other (manually opened tab)