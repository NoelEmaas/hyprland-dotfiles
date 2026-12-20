<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Pinta</title>
  <desc>A painting seen from the front: a pale canvas with a stroke of paint in the main color, two dabs of red and orange, and the brush that made the stroke in the highlight, each piece with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{icons.yellow}}"/>
      <stop offset="1" stop-color="{{icons.brightYellow}}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <rect x="72" y="112" width="368" height="288" rx="20" fill="{{icons.iconShadow}}" transform="translate(0 8)"/>
    <rect x="72" y="112" width="368" height="288" rx="20" fill="{{icons.iconPaper}}"/>
    <circle cx="128" cy="168" r="22" fill="{{icons.iconRed}}"/>
    <circle cx="188" cy="168" r="22" fill="{{icons.iconOrange}}"/>
    <path d="M120 316C144 244 184 240 208 286C232 332 270 330 296 272" fill="none" stroke="url(#main)" stroke-width="40" stroke-linecap="round" stroke-linejoin="round"/>
    <g transform="translate(0 8)" fill="none" stroke="{{icons.iconShadow}}" stroke-width="30" stroke-linecap="round">
      <path d="M312 250L420 126"/>
    </g>
    <path d="M306 257L338 220" fill="none" stroke="{{icons.iconInk}}" stroke-width="30"/>
    <path d="M338 220L420 126" fill="none" stroke="{{icons.iconMark}}" stroke-width="30" stroke-linecap="round"/>
  </g>
</svg>
