* Analog Circuits SKY130, ocb_sky130_101_00894. See docs/source-audit.md.
.subckt gap_ocb_101_00894 vdd vin1 vout1 vss
C1 vin1 vout1 1p
R2 vin1 n5 10k
C3 n5 n4 1p
${prefix}4 n6 vin1 n8 vss ${nmos} ${width}
${prefix}5 n6 n13 vdd vdd ${pmos} ${mir}
G6 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
G8 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n6 n4 n9 vss ${nmos} ${width}
${prefix}10 n6 n14 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n6 n10 vss ${nmos} ${width}
${prefix}15 n7 n15 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n6 n7 1p
${prefix}20 vout1 n6 n11 vss ${nmos} ${width}
${prefix}21 vout1 n16 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
G24 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 vout1 1p
${prefix}26 vout1 n7 n12 vss ${nmos} ${width}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n7 vout1 1p
.ends gap_ocb_101_00894
