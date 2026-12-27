* Analog Circuits SKY130, ocb_sky130_101_04860. See docs/source-audit.md.
.subckt gap_ocb_101_04860 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
R12 vin1 n5 10k
C13 vin1 n5 1p
${prefix}14 vout1 n4 n9 vss ${nmos} ${width}
${prefix}15 vout1 n15 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R19 n4 vout1 10k
${prefix}20 n6 n4 n10 vss ${nmos} ${width}
${prefix}21 n6 n16 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
G24 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n6 n5 n11 vss ${nmos} ${width}
${prefix}26 n6 n17 vdd vdd ${pmos} ${mir}
G27 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
G29 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 vout1 n6 n12 vss ${nmos} ${width}
${prefix}31 vout1 n18 vdd vdd ${pmos} ${mir}
G32 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n18 n18 vdd vdd ${pmos} ${mir}
G34 n18 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04860
