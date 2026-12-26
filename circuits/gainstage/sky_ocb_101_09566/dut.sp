* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_09566 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
${prefix}9 n7 vin1 n11 vss ${nmos} ${width}
${prefix}10 n7 n18 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n18 n18 vdd vdd ${pmos} ${mir}
G13 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n4 n12 vss ${nmos} ${width}
${prefix}15 n7 n19 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n19 n19 vdd vdd ${pmos} ${mir}
G18 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n5 n13 vss ${nmos} ${width}
${prefix}20 n8 n20 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n20 n20 vdd vdd ${pmos} ${mir}
G23 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 n8 1p
${prefix}25 n8 n7 n14 vss ${nmos} ${width}
${prefix}26 n8 n21 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n21 n21 vdd vdd ${pmos} ${mir}
G29 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n7 n8 1p
${prefix}31 vout1 n7 n15 vss ${nmos} ${width}
${prefix}32 vout1 n22 vdd vdd ${pmos} ${mir}
G33 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n22 n22 vdd vdd ${pmos} ${mir}
G35 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n7 n9 1p
R37 n9 vout1 10k
${prefix}38 vout1 n8 n16 vss ${nmos} ${width}
${prefix}39 vout1 n23 vdd vdd ${pmos} ${mir}
G40 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n23 n23 vdd vdd ${pmos} ${mir}
G42 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n8 vout1 1p
.ends sky_ocb_101_09566
