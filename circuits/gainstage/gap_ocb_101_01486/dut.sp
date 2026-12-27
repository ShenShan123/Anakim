* Analog Circuits SKY130, ocb_sky130_101_01486. See docs/source-audit.md.
.subckt gap_ocb_101_01486 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
G10 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
R12 vin1 vout1 10k
C13 vin1 vout1 1p
${prefix}14 n5 n4 n9 vss ${nmos} ${width}
${prefix}15 n5 n14 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n5 1p
${prefix}20 vout1 n4 n10 vss ${nmos} ${width}
${prefix}21 vout1 n15 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
G24 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 n6 1p
R26 n6 vout1 10k
${prefix}27 vout1 n5 n11 vss ${nmos} ${width}
${prefix}28 vout1 n16 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n16 n16 vdd vdd ${pmos} ${mir}
G31 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n5 vout1 1p
.ends gap_ocb_101_01486
