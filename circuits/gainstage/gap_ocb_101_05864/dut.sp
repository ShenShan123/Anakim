* Analog Circuits SKY130, ocb_sky130_101_05864. See docs/source-audit.md.
.subckt gap_ocb_101_05864 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n11 vss ${nmos} ${width}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
G9 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n6 1p
R13 n6 n5 10k
R14 n4 n8 10k
C15 n8 n7 1p
${prefix}16 n9 n4 n12 vss ${nmos} ${width}
${prefix}17 n9 n18 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n9 n5 n13 vss ${nmos} ${width}
${prefix}22 n9 n19 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n9 n7 n14 vss ${nmos} ${width}
${prefix}27 n9 n20 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n20 n20 vdd vdd ${pmos} ${mir}
G30 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 vout1 n9 n15 vss ${nmos} ${width}
${prefix}32 vout1 n21 vdd vdd ${pmos} ${mir}
G33 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_05864
