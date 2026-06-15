---
name: Nocturnal Precision
colors:
  surface: '#0e1323'
  surface-dim: '#0e1323'
  surface-bright: '#34384a'
  surface-container-lowest: '#080d1d'
  surface-container-low: '#161b2b'
  surface-container: '#1a1f30'
  surface-container-high: '#25293a'
  surface-container-highest: '#2f3446'
  on-surface: '#dee1f9'
  on-surface-variant: '#c2c6d8'
  inverse-surface: '#dee1f9'
  inverse-on-surface: '#2b3041'
  outline: '#8c90a1'
  outline-variant: '#424655'
  surface-tint: '#b3c5ff'
  primary: '#b3c5ff'
  on-primary: '#002a76'
  primary-container: '#246bfd'
  on-primary-container: '#fffeff'
  inverse-primary: '#0054d8'
  secondary: '#bdf4ff'
  on-secondary: '#00363d'
  secondary-container: '#00e3fd'
  on-secondary-container: '#00616d'
  tertiary: '#c0c7cf'
  on-tertiary: '#2a3137'
  tertiary-container: '#70777e'
  on-tertiary-container: '#ffffff'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#dbe1ff'
  primary-fixed-dim: '#b3c5ff'
  on-primary-fixed: '#00174a'
  on-primary-fixed-variant: '#003ea6'
  secondary-fixed: '#9cf0ff'
  secondary-fixed-dim: '#00daf3'
  on-secondary-fixed: '#001f24'
  on-secondary-fixed-variant: '#004f58'
  tertiary-fixed: '#dce3eb'
  tertiary-fixed-dim: '#c0c7cf'
  on-tertiary-fixed: '#151c22'
  on-tertiary-fixed-variant: '#40484e'
  background: '#0e1323'
  on-background: '#dee1f9'
  surface-variant: '#2f3446'
typography:
  display:
    fontFamily: Inter
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  margin-mobile: 20px
  gutter-mobile: 12px
---

## Brand & Style

The design system is engineered for a premium, science-backed sleep monitoring experience. The brand personality is calm, authoritative, and sophisticated, designed to be used in low-light environments without causing eye strain. 

The aesthetic leans heavily into **Glassmorphism** and **Minimalism**, utilizing the depth of OLED blacks to create a sense of infinite space. UI elements appear as frosted glass panes floating in a deep nocturnal void, emphasizing a "quiet" interface that reduces cognitive load before sleep. The emotional response is one of security and technological elegance—positioning sleep tracking not as a chore, but as a refined ritual.

## Colors

This design system utilizes a high-contrast palette optimized for OLED displays and nighttime legibility. 

- **Primary (Royal Blue):** Reserved for high-importance data visualizations (Deep Sleep) and primary action buttons.
- **Secondary (Bright Cyan):** Used for active states, live tracking indicators, and "Light Sleep" data segments to provide a clear visual distinction from primary actions.
- **Surface (Deep Navy):** The foundational layer. In dark mode, this provides a softer alternative to pure black while maintaining OLED power-saving benefits.
- **Content (Ice Blue):** All text and iconography use this desaturated blue-white to prevent the harsh "halo" effect often caused by pure white text on dark backgrounds.

## Typography

The typography system relies on **Inter**, chosen for its geometric clarity and exceptional legibility at small sizes. 

To maintain the minimalist aesthetic, font weights are used purposefully: heavier weights (600+) are reserved for data points and headers, while body text remains at regular weight (400) to ensure the interface feels light. Letter spacing is slightly tightened for headlines to provide a premium "editorial" feel and opened slightly for small labels to maintain readability on glowing screens.

## Layout & Spacing

This design system follows a 4px baseline grid. For mobile layouts, it utilizes a **Fluid Grid** with a standard 20px outer margin to ensure content doesn't bleed into the edge of curved displays.

Layouts should prioritize vertical rhythm, using generous "xl" (32px) spacing between major sections (e.g., Sleep Score vs. Heart Rate Chart) to provide breathing room. Interactive elements must maintain a minimum touch target of 44x44px, even when visually appearing smaller.

## Elevation & Depth

Depth is established through **Glassmorphism** rather than traditional drop shadows. 

1.  **Base Layer:** Pure Deep Navy (#0A0F1F).
2.  **Card Layer:** 40% Opacity Navy Blue with a 20px Backdrop Blur.
3.  **Bordering:** Every glass container must have a subtle 1px solid border in Ice Blue (#E1E8F0) at 10-15% opacity to define the shape against the dark background.
4.  **Luminous Glow:** Active elements (like the current sleep phase) utilize a soft outer glow (12px blur) using the Secondary Accent color (#00E5FF) to simulate a "live" state.

## Shapes

The shape language is "Rounded," striking a balance between organic comfort and technical precision. 

- **Standard Containers:** Use a 16px radius (`rounded-lg`) to evoke a sense of softness and safety.
- **Interactive Controls:** Buttons and input fields use an 8px radius to feel more precise and actionable.
- **Data Visuals:** Bar charts and progress indicators should use fully rounded (pill-shaped) caps to maintain the fluid, "liquid" feel of the sleep data.

## Components

### Buttons
- **Primary:** Solid Royal Blue (#246BFD) with Ice Blue text. High-contrast, no shadow, subtle inner glow on hover/active.
- **Secondary/Ghost:** Transparent background with a 1px Ice Blue border. Used for "Dismiss" or "View Details."

### Cards (Sleep Metrics)
- Must use the Glassmorphism specification: 40% opacity navy, backdrop blur, and 1px subtle border. 
- Headers within cards should use `label-sm` in all-caps for a technical metadata look.

### Chips & Tags
- Used for "Mood" or "Sleep Factors" (e.g., "Caffeine," "Stress").
- Style: Pill-shaped, semi-transparent Royal Blue background with centered Ice Blue text.

### Inputs & Toggles
- **Toggles:** The track should be a dark Navy (darker than the base). The "thumb" should be Ice Blue, turning Bright Cyan when toggled "On."
- **Input Fields:** Minimalist underlines or ghost-style boxes. Focus state is indicated by the 1px border increasing in opacity to 60%.

### Lists
- Items are separated by low-opacity Ice Blue lines (5% opacity). 
- Icons in lists should be contained within a 32px circular glass container.

### Sleep Charting
- **Deep Sleep:** Solid Royal Blue gradients.
- **Light/REM Sleep:** Bright Cyan strokes.
- **Background Grid:** Extremely faint vertical lines marking hours, 2% opacity Ice Blue.