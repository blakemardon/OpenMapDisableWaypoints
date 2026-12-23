# OpenMap – Disable Waypoints

Standalone World of Warcraft Forever compatibility addon for using OpenMap with Map Pin Enhanced. It leaves OpenMap's stitched map, seamless zoom, artwork, quest markers, and other map icons alone, while stopping OpenMap from drawing or operating its own waypoint layer.

## Install

Copy the `OpenMapDisableWaypoints` folder into:

`World of Warcraft\\_classic_era_\\Interface\\AddOns\\`

Enable both **OpenMap** and **OpenMap - Disable Waypoints** in the character selection addon list. The `.toc` declares OpenMap as a required dependency, so the compatibility addon loads after it.

## What it changes

The current OpenMap source (`OpenMap/Map/Nav.lua` and `OpenMap/Map/Pins.lua`) keeps its waypoint renderer in a private pin set and obtains the point through the public `worldmap.WaypointPoint` method. This addon replaces that one method with a no-result function. On OpenMap's normal waypoint, tracking, zone, and map refreshes, its renderer clears its private set and has no point to redraw.

It also disables only OpenMap's waypoint entry points (`DropWaypoint`, `TrackPoint`, `ClearPin`, and pin mode). It does not override `C_Map`, `C_SuperTrack`, or any Blizzard navigation function.

For Ctrl-click, OpenMap itself treats `ctrlClickPin = false` as “let the game or another addon handle it.” The addon supplies that value through a temporary proxy instead of modifying OpenMap's saved variables. The original setting therefore remains intact, and disabling this addon followed by `/reload` restores OpenMap's normal behavior.

## Compatibility notes

- Tested against the current upstream layout where OpenMap exports `_G.OpenMap`, and its `worldmap` module exposes `WaypointPoint`, `DropWaypoint`, `TrackPoint`, `ClearPin`, and `SetPinMode`.
- If a future OpenMap version removes or renames that namespace/module, this addon exits quietly rather than touching Blizzard APIs. Check for an updated compatibility release in that case.
- This addon deliberately does not remove existing OpenMap map-note pins. It blocks OpenMap's waypoint rendering and waypoint creation/management, preserving unrelated map icons and saved notes.
- Changes take effect after login. As with all WoW addons, toggling it requires `/reload` to change behavior.

## Verification checklist

1. Ctrl-click a location: Map Pin Enhanced should create the only visible enhanced pin.
2. Stop and restart tracking: OpenMap should not redraw a second waypoint.
3. Pan, zoom, change zones, and reopen the map: the duplicate should remain absent.
4. Disable this addon and reload: OpenMap returns to its unmodified waypoint behavior.
