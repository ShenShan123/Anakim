* Analog Circuits SKY130, ocb_sky130_101_09584. See docs/source-audit.md.
.subckt gap_ocb_101_09584 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}8 vout1 n12 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
G11 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 n5 vout1 10k
R14 vin1 n6 10k
C15 n6 vout1 1p
${prefix}16 vout1 n4 n9 vss ${nmos} ${width}
${prefix}17 vout1 n13 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
G20 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 vout1 1p
${prefix}22 vout1 n4 n10 vss ${nmos} ${width}
${prefix}23 vout1 n14 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n14 n14 vdd vdd ${pmos} ${mir}
G26 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n4 vout1 1p
.ends gap_ocb_101_09584
