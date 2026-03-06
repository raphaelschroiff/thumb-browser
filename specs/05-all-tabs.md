# Feature Specification: All Tabs

## Overview
The all Tabs feature provides users with an overview of all open tabs in the browser. It allows users to easily switch between tabs, close tabs, and open new tabs. The all Tabs view should be visually appealing and provide a seamless user experience.

## Feature Requirements
1. The all Tabs view should be accessible from the *left* Swipe Menu by selecting the "All Tabs" menu item.
2. The all Tabs view should display a two column grid of thumbnail previews of all open tabs and should be sized appropriately to fit the screen while still providing a clear view of the tab's content. The tab previews in the grid should have a square aspect ratio. The all Tabs view  should be displayed in the main view of the app, not in a modal. 
3. When the all tabs view is shown, it should animate the current tab to shrink down to the size of a thumbnail and move to its position in the grid. When the all tabs view is dismissed, the selected tab should animate back to its normal size and position. The animations should be smooth and visually appealing, providing a clear visual connection between the current tab and its thumbnail in the all Tabs view. 
4. Each tab preview should have a square thumbnail image of the tab's current web page at the top, and a 44pt-tall bottom bar containing the page title and a 40pt close button on the trailing side. Tapping on a tab preview should switch to that tab, while tapping on the close button should close the corresponding tab. The currently active tab should be visually distinguished from the other tabs by a highlighted border.
5. The all tabs view should be scrollable if there are more tabs than can fit on the screen at once.
6. The all Tabs view should have a "New Tab" button in the bottom right corner that allows users to open a new tab directly from the all Tabs view.