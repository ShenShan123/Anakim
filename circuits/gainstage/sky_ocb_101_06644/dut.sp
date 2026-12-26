* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_06644 vdd vin1 vout1 vss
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
C12 vin1 n6 1p
R13 n6 n5 10k
${prefix}14 vout1 n4 n11 vss ${nmos} ${width}
${prefix}15 vout1 n18 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
G18 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R19 n4 vout1 10k
C20 n4 n7 1p
${prefix}21 n8 n4 n12 vss ${nmos} ${width}
${prefix}22 n8 n19 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n8 n5 n13 vss ${nmos} ${width}
${prefix}27 n8 n20 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n20 n20 vdd vdd ${pmos} ${mir}
G30 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n8 n7 n14 vss ${nmos} ${width}
${prefix}32 n8 n21 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 vout1 n8 n15 vss ${nmos} ${width}
${prefix}37 vout1 n22 vdd vdd ${pmos} ${mir}
G38 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n22 n22 vdd vdd ${pmos} ${mir}
G40 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n8 vout1 1p
.ends sky_ocb_101_06644
