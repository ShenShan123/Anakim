* Analog Circuits SKY130, ocb_sky130_101_08740. See docs/source-audit.md.
.subckt gap_ocb_101_08740 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}8 vout1 n12 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
G11 n12 vss cur='v(vdd,vss)*vb*10u/vd'
R12 vin1 vout1 10k
${prefix}13 n5 n4 n8 vss ${nmos} ${width}
${prefix}14 n5 n13 vdd vdd ${pmos} ${mir}
G15 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n13 n13 vdd vdd ${pmos} ${mir}
G17 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 n5 1p
${prefix}19 vout1 n5 n9 vss ${nmos} ${width}
${prefix}20 vout1 n14 vdd vdd ${pmos} ${mir}
G21 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n14 n14 vdd vdd ${pmos} ${mir}
G23 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 vout1 1p
${prefix}25 vout1 n5 n10 vss ${nmos} ${width}
${prefix}26 vout1 n15 vdd vdd ${pmos} ${mir}
G27 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
G29 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R30 n5 vout1 10k
R31 n5 vout1 10k
C32 n5 vout1 1p
.ends gap_ocb_101_08740
