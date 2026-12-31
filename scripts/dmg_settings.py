# -*- coding: utf-8 -*-
import os

app_path = defines.get("app", "build/CeBattery.app")
app_name = os.path.basename(app_path.rstrip("/"))
background_path = defines.get("background", "Resources/dmg-background.png")
icon_path = defines.get("icon", "Resources/AppIcon.icns")

# Disk image format
format = "UDZO"
filesystem = "HFS+"

# Contents
files = [app_path]
symlinks = {"Applications": "/Applications"}

# Custom mounted volume icon (.VolumeIcon.icns)
if os.path.exists(icon_path):
    icon = icon_path

# HiDPI Retina background (dmgbuild auto-pairs @2x PNG into a multi-res TIFF)
if os.path.exists(background_path):
    background = background_path

# Clean Finder window chrome matching 660x400 background
window_rect = ((200, 180), (660, 400))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False

# Icon layout aligned with the two frosted drop pads in dmg-background.png
arrange_by = None
grid_offset = (0, 0)
grid_spacing = 100
scroll_position = (0, 0)
label_pos = "bottom"
text_size = 13
icon_size = 112

icon_locations = {
    app_name: (180, 195),
    "Applications": (480, 195),
}
