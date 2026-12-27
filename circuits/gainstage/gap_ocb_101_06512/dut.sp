* Analog Circuits SKY130, ocb_sky130_101_06512. See docs/source-audit.md.
.subckt gap_ocb_101_06512 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 n5 vout1 1p
${prefix}9 n6 n4 n8 vss ${nmos} ${width}
${prefix}10 n6 n12 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
G13 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 vout1 n6 n9 vss ${nmos} ${width}
${prefix}15 vout1 n13 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
G18 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n6 n10 vss ${nmos} ${width}
${prefix}20 vout1 n14 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n14 n14 vdd vdd ${pmos} ${mir}
G23 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 vout1 1p
R25 n6 vout1 10k
.ends gap_ocb_101_06512
