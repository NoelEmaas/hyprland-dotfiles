<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Application</title>
  <desc>A generic application window seen from the front: a dark frame with a titlebar in the main color and window buttons in the highlight, with hard shadows.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{icons.green}}"/>
      <stop offset="1" stop-color="{{icons.brightGreen}}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <rect x="76" y="92" width="360" height="328" rx="22" fill="{{icons.iconShadow}}" transform="translate(0 8)"/>
    <rect x="76" y="92" width="360" height="328" rx="22" fill="{{icons.iconBody}}" stroke="{{icons.iconEdge}}" stroke-width="3"/>
    <path d="M77.5 114Q77.5 93.5 98 93.5H414Q434.5 93.5 434.5 114V162H77.5Z" fill="{{icons.iconShadow}}" transform="translate(0 6)"/>
    <path d="M77.5 114Q77.5 93.5 98 93.5H414Q434.5 93.5 434.5 114V162H77.5Z" fill="url(#main)"/>
    <circle cx="362" cy="128" r="11" fill="{{icons.iconBody}}" opacity=".75"/>
    <circle cx="398" cy="128" r="11" fill="{{icons.iconMark}}"/>
    <rect x="196" y="226" width="120" height="120" rx="22" fill="{{icons.iconShadow}}" transform="translate(0 6)"/>
    <rect x="196" y="226" width="120" height="120" rx="22" fill="none" stroke="{{icons.iconEdge}}" stroke-width="18"/>
    <rect x="234" y="264" width="44" height="44" rx="10" fill="{{icons.iconMark}}"/>
  </g>
</svg>
