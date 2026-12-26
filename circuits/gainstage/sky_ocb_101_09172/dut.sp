* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_09172 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n10 vss ${nmos} ${width}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n5 n4 n11 vss ${nmos} ${width}
${prefix}13 n5 n18 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
G16 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n5 n12 vss ${nmos} ${width}
${prefix}18 vout1 n19 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n19 n19 vdd vdd ${pmos} ${mir}
G21 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n6 1p
R23 n6 vout1 10k
R24 n5 n7 10k
${prefix}25 n8 n5 n13 vss ${nmos} ${width}
${prefix}26 n8 n20 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n20 n20 vdd vdd ${pmos} ${mir}
G29 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 n8 1p
${prefix}31 n8 n7 n14 vss ${nmos} ${width}
${prefix}32 n8 n21 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n7 n8 1p
${prefix}37 vout1 n8 n15 vss ${nmos} ${width}
${prefix}38 vout1 n22 vdd vdd ${pmos} ${mir}
G39 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n22 n22 vdd vdd ${pmos} ${mir}
G41 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C42 n8 vout1 1p
.ends sky_ocb_101_09172
