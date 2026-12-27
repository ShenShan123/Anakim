* Analog Circuits SKY130, ocb_sky130_101_09710. See docs/source-audit.md.
.subckt gap_ocb_101_09710 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}8 vout1 n11 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
R12 vin1 vout1 10k
R13 vin1 n5 10k
C14 n5 vout1 1p
${prefix}15 vout1 n4 n8 vss ${nmos} ${width}
${prefix}16 vout1 n12 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 vout1 1p
${prefix}21 vout1 n4 n9 vss ${nmos} ${width}
${prefix}22 vout1 n13 vdd vdd ${pmos} ${mir}
G23 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n13 n13 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n4 vout1 1p
.ends gap_ocb_101_09710
