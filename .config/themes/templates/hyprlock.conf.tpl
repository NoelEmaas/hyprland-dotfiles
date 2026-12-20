general {
    hide_cursor = true
    ignore_empty_input = true
}

background {
    monitor =
    path = {{state}}/background
    color = rgb({{wallpaper:bare}})
    blur_passes = 2
    brightness = 0.7
}

label {
    monitor =
    text = $TIME
    color = rgb({{text:bare}})
    font_family = {{font}}
    font_size = 72
    position = 0, 120
    halign = center
    valign = center
}

input-field {
    monitor =
    size = 300, 48
    rounding = 12
    outline_thickness = 1
    outer_color = rgb({{track:bare}})
    inner_color = rgb({{raised:bare}})
    font_color = rgb({{text:bare}})
    font_family = {{font}}
    check_color = rgb({{accent:bare}})
    fail_color = rgb({{red:bare}})
    placeholder_text = Password
    fail_text = $FAIL
    fade_on_empty = false
    dots_center = true
    position = 0, -40
    halign = center
    valign = center
}
