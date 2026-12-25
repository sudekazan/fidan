# Çiftlik çizimleri

Çiftlikteki bina, hayvan ve ekinlerin SVG kaynakları. Değişince:
`python3 tool/gen_farm_art.py && dart format lib/features/farm/art`

### cowTail

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 -4 18 32">
<path d="M0 0Q9 6 6 22" stroke="#8A5A3C" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<path d="M6 20q-4 5 0 8q4 -3 0 -8" fill="#5E3B26"/>
</svg>
```

### cowLegFar

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-5 -5 10 24">
<path d="M0 0V14" stroke="#D9CDBB" stroke-width="7" stroke-linecap="round"/>
</svg>
```

### cowLegNear

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-5 -5 10 24">
<path d="M0 0V14" stroke="#FBF6EC" stroke-width="7" stroke-linecap="round"/>
</svg>
```

### cowBody

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-27 -43 60 42">
<ellipse cx="13" cy="-11" rx="8" ry="6" fill="#F0A9A0"/>
<rect x="-24" y="-40" width="54" height="30" rx="14" fill="#FBF6EC"/>
<path d="M-4 -40H12Q16 -28 5 -25Q-6 -26-4 -40ZM30 -28Q18 -30 19 -20Q24 -11 28 -18Q30 -22 30 -28ZM-20 -22Q-10 -24-9 -15Q-13 -10-18 -13Q-22 -17-20 -22Z" fill="#8A5A3C"/>
</svg>
```

### cowHead

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-52 -62 46 44">
<path d="M-38 -50Q-42 -57-37 -59M-22 -50Q-18 -57-23 -59" stroke="#E4C88F" stroke-width="3.4" fill="none" stroke-linecap="round"/>
<ellipse cx="-43" cy="-45" rx="6" ry="3.4" fill="#8A5A3C" transform="rotate(14 -43 -45)"/>
<ellipse cx="-17" cy="-45" rx="6" ry="3.4" fill="#8A5A3C" transform="rotate(-14 -17 -45)"/>
<rect x="-40" y="-52" width="20" height="28" rx="9" fill="#FBF6EC"/>
<path d="M-40 -42Q-40 -52-31 -52V-38Q-38 -36-40 -42Z" fill="#8A5A3C"/>
<rect x="-42" y="-35" width="24" height="14" rx="7" fill="#F3B9AE"/>
<circle cx="-35" cy="-28" r="1.6" fill="#A8665B"/>
<circle cx="-25" cy="-28" r="1.6" fill="#A8665B"/>
<circle cx="-35" cy="-41" r="2" fill="#FBF6EC"/>
<circle cx="-35" cy="-41" r="1.5" fill="#1C2621"/>
<circle cx="-25" cy="-41" r="1.8" fill="#1C2621"/>
</svg>
```

### henLeg

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-3 -2 6 10">
<path d="M0 0V6" stroke="#DE9A3C" stroke-width="2" stroke-linecap="round"/>
</svg>
```

### henWhite

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-22 -40 42 38">
<path d="M-13 -24Q-13 -5 2 -5Q15 -6 16 -24Q9 -16 0 -18Q-3 -30-9 -30Q-14 -30-13 -24Z" fill="#FBF6EC"/>
<path d="M-1 -15Q9 -17 10 -11Q4 -7-1 -15Z" fill="#00000016"/>
<path d="M-13 -30q0 -5 3 -3q1 -5 4 -1q3 -2 2 3" fill="#CF4B3C"/>
<path d="M-13 -25L-19 -22L-13 -21Z" fill="#DE9A3C"/>
<circle cx="-9.5" cy="-25" r="1.5" fill="#1C2621"/>
<path d="M-13 -20q-2 5 1 5q2 -1 1 -5" fill="#CF4B3C"/>
</svg>
```

### henBrown

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-22 -40 42 38">
<path d="M-13 -24Q-13 -5 2 -5Q15 -6 16 -24Q9 -16 0 -18Q-3 -30-9 -30Q-14 -30-13 -24Z" fill="#D9905A"/>
<path d="M-1 -15Q9 -17 10 -11Q4 -7-1 -15Z" fill="#00000016"/>
<path d="M-13 -30q0 -5 3 -3q1 -5 4 -1q3 -2 2 3" fill="#CF4B3C"/>
<path d="M-13 -25L-19 -22L-13 -21Z" fill="#DE9A3C"/>
<circle cx="-9.5" cy="-25" r="1.5" fill="#1C2621"/>
<path d="M-13 -20q-2 5 1 5q2 -1 1 -5" fill="#CF4B3C"/>
</svg>
```

### barn

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-60 -118 118 138">
<g transform="translate(0 0) scale(1)">
<path d="M-46 -8L0 15V-32L-46 -55Z" fill="#B9583F"/>
<path d="M46 -8L0 15V-32L46 -55Z" fill="#CF6E50"/>
<path d="M0 -32L46 -55L23 -88Z" fill="#CF6E50"/>
<path d="M0 -32L23 -88L-24 -111L-46 -55Z" fill="#7A4632"/>
<path d="M-50 -53L-24 -111L-27 -114L-55 -55ZM0 -28L23 -84L50 -53L52 -58L23 -92L-3 -30Z" fill="#F4E7D3"/>
<path d="M12 9V-22L34 -33V-2Z" fill="#F4E7D3"/>
<path d="M15 5V-19L31 -27V-3Z" fill="#8F4633"/>
<path d="M15 5L31 -27M15 -19L31 -3" stroke="#F4E7D3" stroke-width="2"/>
<circle cx="23" cy="-58" r="6" fill="#F4E7D3"/>
</g>
</svg>
```

### house

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-62 -130 124 152">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-50 -10L0 15V-30L-50 -55Z" fill="#E9D3AC"/>
<path d="M50 -10L0 15V-30L50 -55Z" fill="#F8EBCF"/>
<path d="M0 -30L50 -55L25 -92Z" fill="#F8EBCF"/>
<path d="M-57 -52L-27 -112L30 -90L2 -24Z" fill="#3F7A5C"/>
<path d="M-50 -66L6 -38M-43 -80L13 -52M-36 -94L20 -66" stroke="#35694E" stroke-width="2.4"/>
<path d="M2 -24L30 -90L57 -56L52 -51L29 -80L7 -23Z" fill="#fff"/>
<path d="M-22 -98V-126L-10 -121V-93Z" fill="#B9583F"/>
<path d="M-10 -93V-121L-2 -125V-97Z" fill="#CF6E50"/>
<path d="M12 9V-20L30 -29V0Z" fill="#9C5A38"/>
<circle cx="26" cy="-13" r="1.8" fill="#F0BE48"/>
<path d="M-40 -18V-38L-24 -30V-10ZM-18 -7V-27L-7 -21.500V-1.500Z" fill="#9CCBD6" stroke="#fff" stroke-width="3"/>
<circle cx="25" cy="-57" r="7" fill="#9CCBD6" stroke="#fff" stroke-width="3"/>
<path d="M8 13L32 1L40 5L16 18Z" fill="#D8BE91"/>
</g>
</svg>
```

### silo

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-22 -102 44 112">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-16 -78V-2A16 7 0 0 0 16 -2V-78Z" fill="#DCE4E0"/>
<path d="M4 -78V5A16 7 0 0 0 16 -2V-78Z" fill="#BFCBC5"/>
<path d="M-16 -55A16 7 0 0 0 16 -55M-16 -30A16 7 0 0 0 16 -30" stroke="#A9B8B0" stroke-width="2" fill="none"/>
<path d="M-18 -76Q0 -112 18 -76A18 8 0 0 1-18 -76Z" fill="#CF6E50"/>
</g>
</svg>
```

### coop

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-38 -76 76 98">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-24 -4V6M24 -4V6M0 7V17" stroke="#7A5233" stroke-width="5"/>
<path d="M-28 -6L0 8V-22L-28 -36Z" fill="#C98F4E"/>
<path d="M28 -6L0 8V-22L28 -36Z" fill="#DDA964"/>
<path d="M0 -22L28 -36L14 -56Z" fill="#DDA964"/>
<path d="M-34 -36L-16 -72L16 -58L-2 -20Z" fill="#4F7F64"/>
<path d="M-2 -20L16 -58L33 -36L30 -33L15 -52L2 -19Z" fill="#F4E7D3"/>
<ellipse cx="14" cy="-15" rx="7" ry="10" fill="#6B4427"/>
<path d="M14 -5L30 12" stroke="#7A5233" stroke-width="6"/>
</g>
</svg>
```

### bale

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -30 40 38">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-16 -4L0 4V-10L-16 -18Z" fill="#CF9B40"/>
<path d="M16 -4L0 4V-10L16 -18Z" fill="#E3B354"/>
<path d="M0 -26L16 -18L0 -10L-16 -18Z" fill="#F0CB74"/>
<path d="M-10 -1V-15L6 -23M10 -1V-15L-6 -23" stroke="#B4802F" stroke-width="1.6" fill="none"/>
</g>
</svg>
```

### board

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -56 64 60">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-18 0V-34M18 0V-34" stroke="#7A5233" stroke-width="5" stroke-linecap="round"/>
<rect x="-26" y="-50" width="52" height="32" rx="4" fill="#A9754A" stroke="#7A5233" stroke-width="3"/>
<rect x="-20" y="-45" width="12" height="14" fill="#FFF7E4" transform="rotate(-4 -14 -38)"/>
<rect x="-5" y="-44" width="12" height="16" fill="#FFE9B8"/>
<rect x="10" y="-45" width="11" height="13" fill="#FFF7E4" transform="rotate(5 15 -38)"/>
</g>
</svg>
```

### wheatSprout

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-10 -16 20 20">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M0 0V-9M0 -4Q-6 -6-7 -11M0 -5Q6 -7 7 -12" stroke="#5E9A5B" stroke-width="2.4" fill="none" stroke-linecap="round"/>
</g>
</svg>
```

### wheatGreen

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-16 -48 32 52">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-2.0 0Q-3.0 -14.0 -10 -23.4" stroke="#6FA55E" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-12.4" cy="-17.4" rx="2" ry="3.4" transform="rotate(-24 -12.4 -17.4)" fill="#7FAE63"/>
<ellipse cx="-7.6" cy="-17.4" rx="2" ry="3.4" transform="rotate(24 -7.6 -17.4)" fill="#9CC277"/>
<ellipse cx="-12.4" cy="-21.4" rx="2" ry="3.4" transform="rotate(-24 -12.4 -21.4)" fill="#7FAE63"/>
<ellipse cx="-7.6" cy="-21.4" rx="2" ry="3.4" transform="rotate(24 -7.6 -21.4)" fill="#9CC277"/>
<ellipse cx="-12.4" cy="-25.4" rx="2" ry="3.4" transform="rotate(-24 -12.4 -25.4)" fill="#7FAE63"/>
<ellipse cx="-7.6" cy="-25.4" rx="2" ry="3.4" transform="rotate(24 -7.6 -25.4)" fill="#9CC277"/>
<ellipse cx="-12.4" cy="-29.4" rx="2" ry="3.4" transform="rotate(-24 -12.4 -29.4)" fill="#7FAE63"/>
<ellipse cx="-7.6" cy="-29.4" rx="2" ry="3.4" transform="rotate(24 -7.6 -29.4)" fill="#9CC277"/>
<ellipse cx="-10" cy="-33.4" rx="2" ry="3.6" fill="#9CC277"/>
<path d="M2.0 0Q3.0 -15.0 10 -25.0" stroke="#6FA55E" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="7.6" cy="-19.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -19.0)" fill="#7FAE63"/>
<ellipse cx="12.4" cy="-19.0" rx="2" ry="3.4" transform="rotate(24 12.4 -19.0)" fill="#9CC277"/>
<ellipse cx="7.6" cy="-23.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -23.0)" fill="#7FAE63"/>
<ellipse cx="12.4" cy="-23.0" rx="2" ry="3.4" transform="rotate(24 12.4 -23.0)" fill="#9CC277"/>
<ellipse cx="7.6" cy="-27.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -27.0)" fill="#7FAE63"/>
<ellipse cx="12.4" cy="-27.0" rx="2" ry="3.4" transform="rotate(24 12.4 -27.0)" fill="#9CC277"/>
<ellipse cx="7.6" cy="-31.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -31.0)" fill="#7FAE63"/>
<ellipse cx="12.4" cy="-31.0" rx="2" ry="3.4" transform="rotate(24 12.4 -31.0)" fill="#9CC277"/>
<ellipse cx="10" cy="-35.0" rx="2" ry="3.6" fill="#9CC277"/>
<path d="M0.0 0Q0.0 -17.8 0 -29.6" stroke="#6FA55E" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-2.4" cy="-23.6" rx="2" ry="3.4" transform="rotate(-24 -2.4 -23.6)" fill="#7FAE63"/>
<ellipse cx="2.4" cy="-23.6" rx="2" ry="3.4" transform="rotate(24 2.4 -23.6)" fill="#9CC277"/>
<ellipse cx="-2.4" cy="-27.6" rx="2" ry="3.4" transform="rotate(-24 -2.4 -27.6)" fill="#7FAE63"/>
<ellipse cx="2.4" cy="-27.6" rx="2" ry="3.4" transform="rotate(24 2.4 -27.6)" fill="#9CC277"/>
<ellipse cx="-2.4" cy="-31.6" rx="2" ry="3.4" transform="rotate(-24 -2.4 -31.6)" fill="#7FAE63"/>
<ellipse cx="2.4" cy="-31.6" rx="2" ry="3.4" transform="rotate(24 2.4 -31.6)" fill="#9CC277"/>
<ellipse cx="-2.4" cy="-35.6" rx="2" ry="3.4" transform="rotate(-24 -2.4 -35.6)" fill="#7FAE63"/>
<ellipse cx="2.4" cy="-35.6" rx="2" ry="3.4" transform="rotate(24 2.4 -35.6)" fill="#9CC277"/>
<ellipse cx="0" cy="-39.6" rx="2" ry="3.6" fill="#9CC277"/>
</g>
</svg>
```

### wheatRipe

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-16 -58 32 62">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M-2.0 0Q-3.0 -18.0 -10 -30.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-12.4" cy="-24.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -24.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-24.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -24.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-28.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -28.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-28.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -28.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -32.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-32.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -32.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -36.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-36.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -36.0)" fill="#E9BC55"/>
<ellipse cx="-10" cy="-40.0" rx="2" ry="3.6" fill="#E9BC55"/>
<path d="M2.0 0Q3.0 -19.2 10 -32.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="7.6" cy="-26.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -26.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-26.0" rx="2" ry="3.4" transform="rotate(24 12.4 -26.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-30.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -30.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-30.0" rx="2" ry="3.4" transform="rotate(24 12.4 -30.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-34.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -34.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-34.0" rx="2" ry="3.4" transform="rotate(24 12.4 -34.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-38.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -38.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-38.0" rx="2" ry="3.4" transform="rotate(24 12.4 -38.0)" fill="#E9BC55"/>
<ellipse cx="10" cy="-42.0" rx="2" ry="3.6" fill="#E9BC55"/>
<path d="M0.0 0Q0.0 -22.8 0 -38.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-2.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -32.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(24 2.4 -32.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -36.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(24 2.4 -36.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-40.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -40.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-40.0" rx="2" ry="3.4" transform="rotate(24 2.4 -40.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-44.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -44.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-44.0" rx="2" ry="3.4" transform="rotate(24 2.4 -44.0)" fill="#E9BC55"/>
<ellipse cx="0" cy="-48.0" rx="2" ry="3.6" fill="#E9BC55"/>
</g>
</svg>
```

### sunflower

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-18 -56 36 60">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M0 0V-32" stroke="#4F8A50" stroke-width="3" stroke-linecap="round"/>
<path d="M0 -10Q-12 -11-13 -20Q-3 -20 0 -10M0 -14Q11 -14 13 -23Q3 -23 0 -14" fill="#62A05E"/>
<g transform="translate(0 -38)">
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(0)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(30)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(60)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(90)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(120)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(150)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(180)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(210)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(240)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(270)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(300)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(330)" fill="#F0BE48"/>
<circle r="6" fill="#6B4427"/>
<circle r="3.4" fill="#845936"/>
</g>
</g>
</svg>
```

### vine

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -46 40 50">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M0 0V-32" stroke="#8A6240" stroke-width="3.4" stroke-linecap="round"/>
<circle cx="-7" cy="-25" r="9" fill="#4F8F55"/>
<circle cx="7" cy="-28" r="10" fill="#62A262"/>
<circle cx="0" cy="-33" r="8" fill="#74B270"/>
<circle cx="-6" cy="-15" r="3" fill="#7C5AA0"/>
<circle cx="-1" cy="-15" r="3" fill="#8F6CB3"/>
<circle cx="-3.5" cy="-10.5" r="3" fill="#6B4A8E"/>
<circle cx="6" cy="-19" r="3" fill="#8F6CB3"/>
<circle cx="10.5" cy="-19" r="3" fill="#7C5AA0"/>
<circle cx="8" cy="-14.5" r="3" fill="#6B4A8E"/>
</g>
</svg>
```

### iconMilk

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 40 40">
<path d="M-4 -12H4V-7Q9 -3 9 2V11Q9 13 7 13H-7Q-9 13-9 11V2Q-9 -3-4 -7Z" fill="#fff" stroke="#AFC4D2" stroke-width="1.6"/>
<rect x="-5" y="-15" width="10" height="5" rx="2" fill="#5C93B8"/>
<rect x="-9" y="1" width="18" height="6" fill="#CFE2EE"/>
</svg>
```

### iconEgg

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 40 40">
<ellipse cx="-4" cy="2" rx="7" ry="9" fill="#EFD3AE" stroke="#D2AC7C"/>
<ellipse cx="5" cy="4" rx="7" ry="9" fill="#FBF1E0" stroke="#D2AC7C"/>
</svg>
```

### iconWheat

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -22 40 42">
<g transform="translate(0.0 13.0) scale(0.6)">
<path d="M-2.0 0Q-3.0 -18.0 -10 -30.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-12.4" cy="-24.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -24.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-24.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -24.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-28.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -28.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-28.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -28.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -32.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-32.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -32.0)" fill="#E9BC55"/>
<ellipse cx="-12.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(-24 -12.4 -36.0)" fill="#CB9334"/>
<ellipse cx="-7.6" cy="-36.0" rx="2" ry="3.4" transform="rotate(24 -7.6 -36.0)" fill="#E9BC55"/>
<ellipse cx="-10" cy="-40.0" rx="2" ry="3.6" fill="#E9BC55"/>
<path d="M2.0 0Q3.0 -19.2 10 -32.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="7.6" cy="-26.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -26.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-26.0" rx="2" ry="3.4" transform="rotate(24 12.4 -26.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-30.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -30.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-30.0" rx="2" ry="3.4" transform="rotate(24 12.4 -30.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-34.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -34.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-34.0" rx="2" ry="3.4" transform="rotate(24 12.4 -34.0)" fill="#E9BC55"/>
<ellipse cx="7.6" cy="-38.0" rx="2" ry="3.4" transform="rotate(-24 7.6 -38.0)" fill="#CB9334"/>
<ellipse cx="12.4" cy="-38.0" rx="2" ry="3.4" transform="rotate(24 12.4 -38.0)" fill="#E9BC55"/>
<ellipse cx="10" cy="-42.0" rx="2" ry="3.6" fill="#E9BC55"/>
<path d="M0.0 0Q0.0 -22.8 0 -38.0" stroke="#C99A3A" stroke-width="2" fill="none" stroke-linecap="round"/>
<ellipse cx="-2.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -32.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-32.0" rx="2" ry="3.4" transform="rotate(24 2.4 -32.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -36.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-36.0" rx="2" ry="3.4" transform="rotate(24 2.4 -36.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-40.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -40.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-40.0" rx="2" ry="3.4" transform="rotate(24 2.4 -40.0)" fill="#E9BC55"/>
<ellipse cx="-2.4" cy="-44.0" rx="2" ry="3.4" transform="rotate(-24 -2.4 -44.0)" fill="#CB9334"/>
<ellipse cx="2.4" cy="-44.0" rx="2" ry="3.4" transform="rotate(24 2.4 -44.0)" fill="#E9BC55"/>
<ellipse cx="0" cy="-48.0" rx="2" ry="3.6" fill="#E9BC55"/>
</g>
</svg>
```

### iconSunflower

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 40 40">
<g transform="translate(0.0 0.0) scale(0.95)">
<g transform="translate(0.0 38.0) scale(1)">
<path d="M0 0V-32" stroke="#4F8A50" stroke-width="3" stroke-linecap="round"/>
<path d="M0 -10Q-12 -11-13 -20Q-3 -20 0 -10M0 -14Q11 -14 13 -23Q3 -23 0 -14" fill="#62A05E"/>
<g transform="translate(0 -38)">
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(0)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(30)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(60)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(90)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(120)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(150)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(180)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(210)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(240)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(270)" fill="#F0BE48"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(300)" fill="#E3A631"/>
<ellipse cx="0" cy="-8.5" rx="3.1" ry="5.6" transform="rotate(330)" fill="#F0BE48"/>
<circle r="6" fill="#6B4427"/>
<circle r="3.4" fill="#845936"/>
</g>
</g>
</g>
</svg>
```

### iconGrapes

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 40 40">
<g transform="translate(0 16) scale(.8)">
<g transform="translate(0.0 0.0) scale(1)">
<path d="M0 0V-32" stroke="#8A6240" stroke-width="3.4" stroke-linecap="round"/>
<circle cx="-7" cy="-25" r="9" fill="#4F8F55"/>
<circle cx="7" cy="-28" r="10" fill="#62A262"/>
<circle cx="0" cy="-33" r="8" fill="#74B270"/>
<circle cx="-6" cy="-15" r="3" fill="#7C5AA0"/>
<circle cx="-1" cy="-15" r="3" fill="#8F6CB3"/>
<circle cx="-3.5" cy="-10.5" r="3" fill="#6B4A8E"/>
<circle cx="6" cy="-19" r="3" fill="#8F6CB3"/>
<circle cx="10.5" cy="-19" r="3" fill="#7C5AA0"/>
<circle cx="8" cy="-14.5" r="3" fill="#6B4A8E"/>
</g>
</g>
</svg>
```

### iconFruit

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 40 40">
<circle cx="-6" cy="-3" r="6.5" fill="#D9604A"/>
<circle cx="6" cy="-3" r="6.5" fill="#E58A4A"/>
<circle cx="0" cy="-8" r="6.5" fill="#C94F3D"/>
<path d="M0 -13Q1 -18 7 -17" stroke="#5E9A5B" stroke-width="2.4" fill="none" stroke-linecap="round"/>
<path d="M-14 1H14L10 15H-10Z" fill="#C08A52"/>
<path d="M-12 8H12" stroke="#A9754A" stroke-width="2"/>
<path d="M-15 1H15" stroke="#8C6038" stroke-width="3.4" stroke-linecap="round"/>
</svg>
```

### sickle

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -22 40 42">
<path d="M-12 14L-3 5" stroke="#8A5A3C" stroke-width="6" stroke-linecap="round"/>
<path d="M-4 6Q-14 -8 0 -16Q14 -20 17 -6Q10 -13 3 -9Q-5 -5 -1 5Z" fill="#DCE6E8" stroke="#8FA3A8" stroke-width="1.5"/>
</svg>
```

### path

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-24 -14 48 28">
<path d="M0 -12.5L23 0L0 12.5L-23 0Z" fill="#CDB98E"/>
<ellipse cx="-10" cy="-1" rx="7.5" ry="4" fill="#A9A79C"/>
<ellipse cx="-10" cy="-2" rx="6.3" ry="3" fill="#CFCDC2"/>
<ellipse cx="3" cy="-6" rx="7" ry="3.6" fill="#A3A196"/>
<ellipse cx="3" cy="-7" rx="5.8" ry="2.6" fill="#C5C3B8"/>
<ellipse cx="12" cy="1" rx="6.5" ry="3.6" fill="#A9A79C"/>
<ellipse cx="12" cy="0" rx="5.3" ry="2.6" fill="#D6D4CA"/>
<ellipse cx="0" cy="5" rx="8" ry="3.8" fill="#A3A196"/>
<ellipse cx="0" cy="4" rx="6.8" ry="2.8" fill="#CCCABF"/>
</svg>
```

### fence

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-18 -34 36 46">
<ellipse cx="0" cy="0" rx="15" ry="4" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-12 -14L12 -1M-12 -21L12 -8" stroke="#E9D9B8" stroke-width="3.4"/>
<path d="M-11.5 -6v-20" stroke="#CDB588" stroke-width="4.4" stroke-linecap="round"/>
<path d="M0 0v-20" stroke="#CDB588" stroke-width="4.4" stroke-linecap="round"/>
<path d="M11.5 6v-20" stroke="#CDB588" stroke-width="4.4" stroke-linecap="round"/>
</svg>
```

### flowerBed

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-26 -16 52 36">
<path d="M-24 0L0 13V17L-24 4Z" fill="#A9A79C"/>
<path d="M24 0L0 13V17L24 4Z" fill="#C5C3B8"/>
<path d="M0 -13L24 0L0 13L-24 0Z" fill="#D6D4CA"/>
<path d="M0 -9.500L17.500 0L0 9.500L-17.500 0Z" fill="#8A5F3F"/>
<path d="M0 -3v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="0" cy="-11" r="3.8" fill="#F2A0B0"/>
<circle cx="0" cy="-11" r="1.5" fill="#F0BE48"/>
<path d="M-8 0v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="-8" cy="-8" r="3.8" fill="#fff"/>
<circle cx="-8" cy="-8" r="1.5" fill="#F0BE48"/>
<path d="M8 0v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="8" cy="-8" r="3.8" fill="#F0C75A"/>
<circle cx="8" cy="-8" r="1.5" fill="#F0BE48"/>
<path d="M-1 3v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="-1" cy="-5" r="3.8" fill="#CF6E50"/>
<circle cx="-1" cy="-5" r="1.5" fill="#F0BE48"/>
<path d="M-12 2v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="-12" cy="-6" r="3.8" fill="#F2A0B0"/>
<circle cx="-12" cy="-6" r="1.5" fill="#F0BE48"/>
<path d="M12 2v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="12" cy="-6" r="3.8" fill="#B79AD9"/>
<circle cx="12" cy="-6" r="1.5" fill="#F0BE48"/>
<path d="M5 6v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="5" cy="-2" r="3.8" fill="#F2A0B0"/>
<circle cx="5" cy="-2" r="1.5" fill="#F0BE48"/>
<path d="M-5 7v-6" stroke="#5E9A5B" stroke-width="1.8"/>
<circle cx="-5" cy="-1" r="3.8" fill="#F0C75A"/>
<circle cx="-5" cy="-1" r="1.5" fill="#F0BE48"/>
</svg>
```

### bench

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-28 -36 58 48">
<ellipse cx="2" cy="2" rx="24" ry="8" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-18 4V-8M16 6V-6M-11 -2V-12M22 0V-12" stroke="#5B6660" stroke-width="3.400" stroke-linecap="round"/>
<path d="M-22 -9L14 -4L24 -11L-12 -16Z" fill="#C98F4E"/>
<path d="M-22 -9L14 -4V0L-22 -5Z" fill="#A9754A"/>
<path d="M14 -4L24 -11V-7L14 0Z" fill="#8C6038"/>
<path d="M-12 -30L24 -25V-19L-12 -24Z" fill="#DDA964"/>
<path d="M-12 -22L24 -17V-12L-12 -17Z" fill="#C98F4E"/>
<path d="M-9 -13V-31M21 -9V-26" stroke="#5B6660" stroke-width="2.600"/>
</svg>
```

### lantern

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-14 -68 28 76">
<ellipse cx="0" cy="0" rx="9" ry="4" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-6 0Q0 4 6 0L4 -5H-4Z" fill="#3E4A44"/>
<path d="M0 -3V-38" stroke="#4F5C55" stroke-width="4"/>
<path d="M-6 -38H6L8 -54H-8Z" fill="#FBE9A9"/>
<path d="M-6 -38H6L8 -54H-8ZM0 -38V-54" stroke="#3E4A44" stroke-width="2" fill="none"/>
<path d="M-11 -54H11L0 -64Z" fill="#3E4A44"/>
<circle cx="0" cy="-46" r="3.400" fill="#F0BE48"/>
</svg>
```

### scarecrow

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -70 64 78">
<ellipse cx="0" cy="0" rx="13" ry="5" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M0 0V-34" stroke="#7A5233" stroke-width="4.500" stroke-linecap="round"/>
<path d="M-24 -33H24" stroke="#7A5233" stroke-width="4" stroke-linecap="round"/>
<path d="M-20 -38L20 -38L19 -27L10 -28L12 -10L-12 -10L-10 -28L-19 -27Z" fill="#5C93B8"/>
<path d="M-12 -10L-10 -28L-19 -27L-20 -38H-4L-3 -10Z" fill="#4C80A3"/>
<path d="M-20 -33l-7 -4M-20 -33l-8 1M-20 -31l-6 5M20 -33l7 -4M20 -33l8 1M20 -31l6 5M-8 -10l-2 6M-2 -10v6M4 -10l1 6M9 -10l3 5" stroke="#E3B354" stroke-width="2.200" stroke-linecap="round"/>
<rect x="2" y="-22" width="7" height="7" fill="#CF6E50"/>
<circle cx="0" cy="-46" r="9" fill="#F3DDB0"/>
<circle cx="-3" cy="-47" r="1.400" fill="#1C2621"/>
<circle cx="4" cy="-47" r="1.400" fill="#1C2621"/>
<path d="M-3 -42Q0 -40 4 -42" stroke="#9C5A38" stroke-width="1.400" fill="none"/>
<path d="M-15 -51Q0 -46 15 -51L8 -54Q6 -66 0 -66Q-6 -66 -8 -54Z" fill="#D9A441"/>
<path d="M-8 -54Q0 -51 8 -54" stroke="#B4433A" stroke-width="2.600" fill="none"/>
</svg>
```

### well

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-28 -68 58 84">
<ellipse cx="2" cy="2" rx="25" ry="10" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-19 -14V0A19 9 0 0 0 19 0V-14Z" fill="#B9B7AC"/>
<path d="M4 -14V9A19 9 0 0 0 19 0V-14Z" fill="#CFCDC2"/>
<path d="M-19 -7A19 9 0 0 0 19 -7M-10 1V7M-2 -5V2M8 1V7M-14 -11V-3M14 -11V-4" stroke="#96948A" stroke-width="1.600" fill="none"/>
<ellipse cx="0" cy="-14" rx="19" ry="9" fill="#DEDCD2"/>
<ellipse cx="0" cy="-14" rx="13.500" ry="6" fill="#4E93A6"/>
<path d="M-16 -13V-46M16 -13V-46" stroke="#7A5233" stroke-width="4"/>
<path d="M-16 -36H16" stroke="#8C6038" stroke-width="4"/>
<path d="M0 -36V-25" stroke="#E9D9B8" stroke-width="1.600"/>
<path d="M-5 -26H5L4 -17H-4Z" fill="#A9754A"/>
<path d="M-25 -42L-8 -64L22 -58L6 -36Z" fill="#CF6E50"/>
<path d="M22 -58L6 -36L9 -35L25 -46Z" fill="#fff"/>
<path d="M-19 -49L11 -43M-14 -56L17 -50" stroke="#B9583F" stroke-width="1.800"/>
</svg>
```

### fountain

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-40 -46 82 70">
<ellipse cx="1" cy="4" rx="38" ry="16" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-34 -8V2A34 15 0 0 0 34 2V-8Z" fill="#B9B7AC"/>
<path d="M8 -8V17A34 15 0 0 0 34 2V-8Z" fill="#CFCDC2"/>
<ellipse cx="0" cy="-8" rx="34" ry="15" fill="#E4E2D9"/>
<ellipse cx="0" cy="-8" rx="28" ry="11.500" fill="#7FC4D3"/>
<ellipse cx="0" cy="-7" rx="22" ry="8" fill="#A5DCE6"/>
<path d="M-5 -6V-30H5V-6Z" fill="#CFCDC2"/>
<path d="M-16 -36Q-14 -26 0 -26Q14 -26 16 -36Z" fill="#C5C3B8"/>
<ellipse cx="0" cy="-36" rx="16" ry="6" fill="#E4E2D9"/>
<ellipse cx="0" cy="-36" rx="12" ry="4" fill="#93D2DE"/>
</svg>
```

### fountainJets

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-26 -56 52 48">
<path d="M0 -36V-52M0 -52Q-8 -56-10 -38M0 -52Q8 -56 10 -38M-15 -35Q-22 -32-22 -12M15 -35Q22 -32 22 -12" stroke="#fff" stroke-width="2.600" fill="none" stroke-linecap="round" stroke-opacity="0.9"/>
</svg>
```

### windmill

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -100 68 118">
<ellipse cx="2" cy="3" rx="32" ry="13" fill="#2B4A2A" fill-opacity="0.16"/>
<path d="M-22 0A22 9 0 0 0 0 9V-70L-14 -66Z" fill="#E9D3AC"/>
<path d="M22 0A22 9 0 0 1 0 9V-70L14 -66Z" fill="#F8EBCF"/>
<path d="M-18 -66L0 -98L18 -66A18 7 0 0 1-18 -66Z" fill="#CF6E50"/>
<path d="M-18 -66L0 -98V-59A18 7 0 0 1-18 -66Z" fill="#B9583F"/>
<path d="M-6 8V-10Q0 -17 6 -10V8Z" fill="#9C5A38"/>
<circle cx="0" cy="-34" r="5" fill="#9CCBD6" stroke="#fff" stroke-width="2.400"/>
</svg>
```

### windmillSail

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-50 -50 100 100">
<g>
<g transform="rotate(0)">
<path d="M0 0V-46" stroke="#7A5233" stroke-width="3.400"/>
<path d="M2 -12H14V-46H2Z" fill="#FFFDF6" stroke="#CDB588" stroke-width="1.600"/>
<path d="M8 -12V-46M2 -23H14M2 -34H14" stroke="#CDB588" stroke-width="1.300"/>
</g>
<g transform="rotate(90)">
<path d="M0 0V-46" stroke="#7A5233" stroke-width="3.400"/>
<path d="M2 -12H14V-46H2Z" fill="#FFFDF6" stroke="#CDB588" stroke-width="1.600"/>
<path d="M8 -12V-46M2 -23H14M2 -34H14" stroke="#CDB588" stroke-width="1.300"/>
</g>
<g transform="rotate(180)">
<path d="M0 0V-46" stroke="#7A5233" stroke-width="3.400"/>
<path d="M2 -12H14V-46H2Z" fill="#FFFDF6" stroke="#CDB588" stroke-width="1.600"/>
<path d="M8 -12V-46M2 -23H14M2 -34H14" stroke="#CDB588" stroke-width="1.300"/>
</g>
<g transform="rotate(270)">
<path d="M0 0V-46" stroke="#7A5233" stroke-width="3.400"/>
<path d="M2 -12H14V-46H2Z" fill="#FFFDF6" stroke="#CDB588" stroke-width="1.600"/>
<path d="M8 -12V-46M2 -23H14M2 -34H14" stroke="#CDB588" stroke-width="1.300"/>
</g>
<circle r="5" fill="#7A5233"/>
</g>
</svg>
```
