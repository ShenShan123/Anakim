* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_03158 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
R8 vin1 n7 10k
C9 n7 n6 1p
${prefix}10 n8 vin1 n11 vss ${nmos} ${width}
${prefix}11 n8 n18 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
G14 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n8 n4 n12 vss ${nmos} ${width}
${prefix}16 n8 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n8 n6 n13 vss ${nmos} ${width}
${prefix}21 n8 n20 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n20 n20 vdd vdd ${pmos} ${mir}
G24 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n9 n8 n14 vss ${nmos} ${width}
${prefix}26 n9 n21 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n21 n21 vdd vdd ${pmos} ${mir}
G29 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n8 n9 1p
${prefix}31 vout1 n8 n15 vss ${nmos} ${width}
${prefix}32 vout1 n22 vdd vdd ${pmos} ${mir}
G33 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n22 n22 vdd vdd ${pmos} ${mir}
G35 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 vout1 n9 n16 vss ${nmos} ${width}
${prefix}37 vout1 n23 vdd vdd ${pmos} ${mir}
G38 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n23 n23 vdd vdd ${pmos} ${mir}
G40 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n9 vout1 1p
.ends sky_ocb_101_03158
