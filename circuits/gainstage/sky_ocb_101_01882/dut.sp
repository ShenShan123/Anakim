* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01882 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 vin1 n5 1p
${prefix}9 n6 vin1 n9 vss ${nmos} ${width}
${prefix}10 n6 n16 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n6 1p
${prefix}15 n6 n4 n10 vss ${nmos} ${width}
${prefix}16 n6 n17 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
G19 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n6 1p
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n18 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
G25 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n7 n6 n12 vss ${nmos} ${width}
${prefix}27 n7 n19 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 vout1 n7 n13 vss ${nmos} ${width}
${prefix}32 vout1 n20 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n7 vout1 1p
${prefix}37 vout1 n7 n14 vss ${nmos} ${width}
${prefix}38 vout1 n21 vdd vdd ${pmos} ${mir}
G39 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n21 n21 vdd vdd ${pmos} ${mir}
G41 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_01882
