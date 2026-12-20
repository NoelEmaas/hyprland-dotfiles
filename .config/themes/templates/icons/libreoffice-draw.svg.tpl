<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>LibreOffice Draw</title>
  <desc>A pale document page with overlapping geometric shapes in the main color, highlight, and body tone, each piece with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{icons.blue}}"/>
      <stop offset="1" stop-color="{{icons.brightBlue}}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <rect x="100" y="76" width="312" height="360" rx="20" fill="{{icons.iconShadow}}" transform="translate(0 8)"/>
    <rect x="100" y="76" width="312" height="360" rx="20" fill="{{icons.iconPaper}}"/>
    <rect x="218" y="218" width="150" height="150" rx="18" fill="{{icons.iconShadow}}" transform="translate(0 7)"/>
    <rect x="218" y="218" width="150" height="150" rx="18" fill="{{icons.iconBody}}"/>
    <circle cx="212" cy="198" r="76" fill="{{icons.iconShadow}}" transform="translate(0 7)"/>
    <circle cx="212" cy="198" r="76" fill="url(#main)"/>
    <path d="M236 226L330 378H142Z" fill="{{icons.iconShadow}}" stroke="{{icons.iconShadow}}" stroke-width="18" stroke-linejoin="round" transform="translate(0 7)"/>
    <path d="M236 226L330 378H142Z" fill="{{icons.iconMark}}" stroke="{{icons.iconMark}}" stroke-width="18" stroke-linejoin="round"/>
  </g>
</svg>
