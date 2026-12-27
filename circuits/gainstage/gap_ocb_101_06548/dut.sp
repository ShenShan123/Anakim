* Analog Circuits SKY130, ocb_sky130_101_06548. See docs/source-audit.md.
.subckt gap_ocb_101_06548 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
${prefix}8 vout1 n4 n8 vss ${nmos} ${width}
${prefix}9 vout1 n13 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 vout1 1p
R14 n4 vout1 10k
${prefix}15 n6 n4 n9 vss ${nmos} ${width}
${prefix}16 n6 n14 vdd vdd ${pmos} ${mir}
G17 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
G19 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n6 1p
${prefix}21 n6 n5 n10 vss ${nmos} ${width}
${prefix}22 n6 n15 vdd vdd ${pmos} ${mir}
G23 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
G25 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n6 1p
${prefix}27 vout1 n6 n11 vss ${nmos} ${width}
${prefix}28 vout1 n16 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n16 n16 vdd vdd ${pmos} ${mir}
G31 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 vout1 1p
.ends gap_ocb_101_06548
