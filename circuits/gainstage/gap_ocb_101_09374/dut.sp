* Analog Circuits SKY130, ocb_sky130_101_09374. See docs/source-audit.md.
.subckt gap_ocb_101_09374 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
C7 vin1 n5 1p
${prefix}8 vout1 n4 n10 vss ${nmos} ${width}
${prefix}9 vout1 n15 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n6 1p
R14 n6 vout1 10k
R15 n4 n7 10k
C16 n7 vout1 1p
${prefix}17 n8 n4 n11 vss ${nmos} ${width}
${prefix}18 n8 n16 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n8 n5 n12 vss ${nmos} ${width}
${prefix}23 n8 n17 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n8 n13 vss ${nmos} ${width}
${prefix}28 vout1 n18 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_09374
