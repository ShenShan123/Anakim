* Analog Circuits SKY130, ocb_sky130_101_05434. See docs/source-audit.md.
.subckt gap_ocb_101_05434 vdd vin1 vout1 vss
C1 vin1 n4 1p
R2 vin1 n6 10k
C3 n6 n5 1p
${prefix}4 n7 vin1 n9 vss ${nmos} ${width}
${prefix}5 n7 n15 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n15 n15 vdd vdd ${pmos} ${mir}
G8 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n7 n4 n10 vss ${nmos} ${width}
${prefix}10 n7 n16 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n5 n11 vss ${nmos} ${width}
${prefix}15 n7 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n7 n12 vss ${nmos} ${width}
${prefix}20 n8 n18 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n18 n18 vdd vdd ${pmos} ${mir}
G23 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n7 n8 1p
${prefix}25 vout1 n7 n13 vss ${nmos} ${width}
${prefix}26 vout1 n19 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n7 vout1 1p
${prefix}31 vout1 n8 n14 vss ${nmos} ${width}
${prefix}32 vout1 n20 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_05434
