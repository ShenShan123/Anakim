* Analog Circuits SKY130, ocb_sky130_101_03728. See docs/source-audit.md.
.subckt gap_ocb_101_03728 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 n4 n6 10k
C8 n6 n5 1p
${prefix}9 n7 n4 n9 vss ${nmos} ${width}
${prefix}10 n7 n14 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n5 n10 vss ${nmos} ${width}
${prefix}15 n7 n15 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n7 n11 vss ${nmos} ${width}
${prefix}20 vout1 n16 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n16 n16 vdd vdd ${pmos} ${mir}
G23 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n7 vout1 1p
${prefix}25 vout1 n7 n12 vss ${nmos} ${width}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
G29 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R30 n7 vout1 10k
C31 n7 vout1 1p
.ends gap_ocb_101_03728
