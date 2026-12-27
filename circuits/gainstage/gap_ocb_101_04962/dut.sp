* Analog Circuits SKY130, ocb_sky130_101_04962. See docs/source-audit.md.
.subckt gap_ocb_101_04962 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 vout1 10k
${prefix}4 n5 vin1 n7 vss ${nmos} ${width}
${prefix}5 n5 n12 vdd vdd ${pmos} ${mir}
G6 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n12 n12 vdd vdd ${pmos} ${mir}
G8 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n5 n4 n8 vss ${nmos} ${width}
${prefix}10 n5 n13 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
G13 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n6 n5 n9 vss ${nmos} ${width}
${prefix}15 n6 n14 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n6 1p
${prefix}20 vout1 n6 n10 vss ${nmos} ${width}
${prefix}21 vout1 n15 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
G24 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 vout1 1p
${prefix}26 vout1 n6 n11 vss ${nmos} ${width}
${prefix}27 vout1 n16 vdd vdd ${pmos} ${mir}
G28 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n16 n16 vdd vdd ${pmos} ${mir}
G30 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 vout1 1p
R32 n6 vout1 10k
.ends gap_ocb_101_04962
