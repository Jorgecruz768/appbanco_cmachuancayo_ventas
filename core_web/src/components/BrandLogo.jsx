export default function BrandLogo({ variant = 'full', tone = 'onRed', height = 48 }) {
  const isFull = variant === 'full'
  const iconSize = isFull ? height * 0.85 : height
  const textColor = tone === 'onRed' ? '#FFFFFF' : '#E30613'

  const icon = (
    <img
      src="/logo_caja_huancayo_icon.png"
      alt=""
      aria-hidden="true"
      className="brand-logo-icon-img"
      style={{ height: `${iconSize}px`, width: `${iconSize}px` }}
    />
  )

  if (!isFull) {
    return (
      <div className="brand-logo-wrap" aria-label="Caja Huancayo">
        {icon}
      </div>
    )
  }

  return (
    <div className="brand-logo-wrap brand-logo-full-row" aria-label="Caja Huancayo">
      {icon}
      <div className="brand-logo-text" style={{ color: textColor }}>
        <span className="brand-logo-caja" style={{ fontSize: `${height * 0.34}px` }}>Caja</span>
        <span className="brand-logo-huancayo" style={{ fontSize: `${height * 0.52}px` }}>Huancayo</span>
      </div>
    </div>
  )
}
