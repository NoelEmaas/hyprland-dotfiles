.pragma library
var close = "M6 6l12 12M18 6 6 18"
var wifi = "M5 12.55a11 11 0 0 1 14 0M8.5 16a6 6 0 0 1 7 0M2 8.8a16 16 0 0 1 20 0M12 20h.01"
var wifiLow = "M8.5 16a6 6 0 0 1 7 0M12 20h.01"
var wifiOff = "M2 2l20 20M8.5 16a6 6 0 0 1 7 0M5 12.55a11 11 0 0 1 5.17-2.39M10.71 5.05A16 16 0 0 1 22 8.8M2 8.8a16 16 0 0 1 4.6-2.7M12 20h.01"
var ethernet = "M4 4h16v12H4zM8 16v4h8v-4M8 8v3M11 8v3M14 8v3M17 8v3"
var bluetooth = "M7 7l10 10-5 5V2l5 5L7 17"
var headphones = "M3 18v-6a9 9 0 0 1 18 0v6M3 16h3v5H4a1 1 0 0 1-1-1zM21 16h-3v5h2a1 1 0 0 0 1-1z"
var speaker = "M11 5 6 9H2v6h4l5 4zM15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14"
var speakerMute = "M11 5 6 9H2v6h4l5 4zM22 9l-6 6M16 9l6 6"
var sun = "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
var monitor = "M3 4h18v12H3zM8 20h8M12 16v4"
var battery = "M2 8h16v8H2zM22 11v2"
var bolt = "M13 2 4 14h7l-1 8 9-12h-7z"
var plug = "M12 22v-5M9 8V2M15 8V2M18 8v5a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4V8Z"
var bell = "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a2 2 0 0 0 3.4 0"
var bellOff = "M8.7 3A6 6 0 0 1 18 8c0 2.6.4 4.6 1 6M17 17H3s3-2 3-9a5 5 0 0 1 .3-1.6M10.3 21a2 2 0 0 0 3.4 0M2 2l20 20"
var code = "M8 6l-6 6 6 6M16 6l6 6-6 6"
var terminal = "M4 17l6-5-6-5M12 19h8"
var globe = "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"
var folder = "M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"
var message = "M21 12a8 8 0 0 1-11.6 7.1L3 21l1.9-6.4A8 8 0 1 1 21 12z"
var music = "M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM21 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z"
var pen = "M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"
var file = "M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5"
var image = "M3 4h18v16H3zM9 8a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3zM21 16l-5-5L5 20"
var calc = "M5 3h14v18H5zM8 7h8M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01"
var layout = "M3 4h18v16H3zM3 9h18M9 9v11"
var gamepad = "M6 11h4M8 9v4M15 12h.01M18 10h.01M17.3 5H6.7a4 4 0 0 0-4 3.6L2 15a3 3 0 0 0 5.3 2.1L9 15h6l1.7 2.1A3 3 0 0 0 22 15l-.7-6.4A4 4 0 0 0 17.3 5z"

var mic = "M9 6a3 3 0 0 1 6 0v6a3 3 0 0 1-6 0zM19 11a7 7 0 0 1-14 0M12 18v3"
var laptop = "M4 5h16v11H4zM2 19h20"
var check = "M5 12l5 5L20 7"

function forApp(cls) {
  var c = String(cls || "").toLowerCase()
  if (/foot|alacritty|kitty|ghostty|terminal|wezterm/.test(c)) return terminal
  if (/code|nvim|neovim|zed|helix|editor|cursor/.test(c)) return code
  if (/chrom|firefox|brave|zen|browser|vivaldi|epiphany/.test(c)) return globe
  if (/nautilus|thunar|files|dolphin/.test(c)) return folder
  if (/signal|slack|discord|telegram|mail|whatsapp/.test(c)) return message
  if (/spotify|cliamp|music/.test(c)) return music
  if (/obsidian|typora|notes/.test(c)) return pen
  if (/calc/.test(c)) return calc
  if (/image|gimp|krita|inkscape/.test(c)) return image
  if (/steam|game/.test(c)) return gamepad
  return layout
}

var moon = "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
var cloud = "M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9z"
var cloudSun = "M12 2v2M4.93 4.93l1.41 1.41M20 12h2M19.07 4.93l-1.41 1.41M15.95 12.65a4 4 0 0 0-5.93-4.61M13 22H7a5 5 0 1 1 4.9-6H13a3 3 0 0 1 0 6z"
var rain = "M4 14.9A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 2.5 8.24M16 14v6M8 14v6M12 16v6"
var snow = "M4 14.9A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 2.5 8.24M8 15h.01M8 19h.01M12 17h.01M12 21h.01M16 15h.01M16 19h.01"
var fog = "M4 14.9A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 2.5 8.24M16 17H7M17 21H9"
var storm = "M6 16.33A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 1.5 8.74M13 11l-4 6h6l-4 6"
var palette = "M12 22a10 10 0 1 1 10-10c0 2.8-2.2 4-4 4h-2a2 2 0 0 0-1.5 3.3A1.7 1.7 0 0 1 12 22zM7.5 10.5h.01M12 7.5h.01M16.5 10.5h.01"
var sliders = "M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6"
var keyboard = "M2 6h20v12H2zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10"
var lock = "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4"
var logout = "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"
var power = "M12 2v10M18.36 6.64a9 9 0 1 1-12.73 0"
var restart = "M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8M3 3v5h5"
var chevron = "M9 18l6-6-6-6"
var coffee = "M17 8h1a4 4 0 1 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4zM6 2v2M10 2v2M14 2v2"
var record = "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 15.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z"
