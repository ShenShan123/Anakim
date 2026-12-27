* Analog Circuits SKY130, ocb_sky130_101_01010. See docs/source-audit.md.
.subckt gap_ocb_101_01010 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
R3 vin1 n6 10k
${prefix}4 n7 vin1 n9 vss ${nmos} ${width}
${prefix}5 n7 n14 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
G8 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n7 n4 n10 vss ${nmos} ${width}
${prefix}10 n7 n15 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n6 n11 vss ${nmos} ${width}
${prefix}15 n7 n16 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
G18 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n7 n12 vss ${nmos} ${width}
${prefix}20 n8 n17 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n7 n8 1p
${prefix}25 vout1 n8 n13 vss ${nmos} ${width}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n8 vout1 1p
.ends gap_ocb_101_01010
