<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Media Player</title>
  <desc>A player seen from the front: a dark screen with a big play button in the main color and a scrubber below it with its handle in the highlight, each piece with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{icons.yellow}}"/>
      <stop offset="1" stop-color="{{icons.brightYellow}}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <rect x="64" y="106" width="384" height="300" rx="20" fill="{{icons.iconShadow}}" transform="translate(0 8)"/>
    <rect x="64" y="106" width="384" height="300" rx="20" fill="{{icons.iconBody}}" stroke="{{icons.iconEdge}}" stroke-width="3"/>
    <path d="M222 172L314 226L222 280Z" fill="{{icons.iconShadow}}" stroke="{{icons.iconShadow}}" stroke-width="28" stroke-linejoin="round" transform="translate(0 8)"/>
    <path d="M222 172L314 226L222 280Z" fill="url(#main)" stroke="url(#main)" stroke-width="28" stroke-linejoin="round"/>
    <rect x="100" y="344" width="312" height="14" rx="7" fill="{{icons.iconEdge}}"/>
    <rect x="100" y="344" width="132" height="14" rx="7" fill="{{icons.iconPaper}}"/>
    <rect x="220" y="322" width="24" height="58" rx="12" fill="{{icons.iconShadow}}" transform="translate(0 6)"/>
    <rect x="220" y="322" width="24" height="58" rx="12" fill="{{icons.iconMark}}"/>
    <rect x="229" y="338" width="6" height="26" rx="3" fill="{{icons.iconShadow}}" opacity=".35"/>
  </g>
</svg>
