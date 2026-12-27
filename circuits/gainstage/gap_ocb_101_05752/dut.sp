* Analog Circuits SKY130, ocb_sky130_101_05752. See docs/source-audit.md.
.subckt gap_ocb_101_05752 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n4 n11 vss ${nmos} ${width}
${prefix}13 vout1 n17 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
G16 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 n6 1p
R18 n6 vout1 10k
${prefix}19 n7 n4 n12 vss ${nmos} ${width}
${prefix}20 n7 n18 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n18 n18 vdd vdd ${pmos} ${mir}
G23 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n4 n7 1p
${prefix}25 n7 n5 n13 vss ${nmos} ${width}
${prefix}26 n7 n19 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 n7 1p
${prefix}31 vout1 n7 n14 vss ${nmos} ${width}
${prefix}32 vout1 n20 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
R36 n7 n8 10k
C37 n8 vout1 1p
.ends gap_ocb_101_05752
