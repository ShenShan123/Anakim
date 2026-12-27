* Analog Circuits SKY130, ocb_sky130_101_03844. See docs/source-audit.md.
.subckt gap_ocb_101_03844 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
G8 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
G10 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
${prefix}12 n5 n4 n8 vss ${nmos} ${width}
${prefix}13 n5 n13 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
G16 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n5 n9 vss ${nmos} ${width}
${prefix}18 vout1 n14 vdd vdd ${pmos} ${mir}
G19 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
G21 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 vout1 1p
${prefix}23 vout1 n5 n10 vss ${nmos} ${width}
${prefix}24 vout1 n15 vdd vdd ${pmos} ${mir}
G25 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n15 n15 vdd vdd ${pmos} ${mir}
G27 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 vout1 1p
R29 n5 vout1 10k
C30 n5 vout1 1p
.ends gap_ocb_101_03844
