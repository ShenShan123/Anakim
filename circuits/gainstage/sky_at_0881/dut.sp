* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0881 ib1 ib2 vb1 vb2 vb3 vb4 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n21 vin1 ib2 vdd ${pmos} ${mir}
${prefix}3 n12 vout1 ib2 vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n24 n14 ${pmos} ${mir}
${prefix}5 n17 vb3 n18 n14 ${pmos} ${mir}
${prefix}6 n24 n16 n14 n14 ${pmos} ${mir}
${prefix}7 n18 n16 n14 n14 ${pmos} ${mir}
${prefix}8 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}14 vout1 n20 vdd vdd ${pmos} ${mir}
${prefix}15 vout1 n21 vss vss ${nmos} ${width}
${prefix}16 n21 vb4 n11 n11 ${nmos} ${width}
${prefix}17 n21 n21 n11 n11 ${nmos} ${width}
${prefix}18 n12 n12 n11 n11 ${nmos} ${width}
${prefix}19 n12 vb4 n11 n11 ${nmos} ${width}
${prefix}20 vout1 n17 n11 n11 ${nmos} ${width}
${prefix}21 n17 n12 n11 n11 ${nmos} ${width}
${prefix}22 n16 n21 n11 n11 ${nmos} ${width}
${prefix}23 n13 vout1 ib1 vss ${nmos} ${width}
${prefix}24 n10 vin1 ib1 vss ${nmos} ${width}
${prefix}25 n19 n15 vss vss ${nmos} ${width}
${prefix}26 n25 n15 vss vss ${nmos} ${width}
${prefix}27 n20 vb2 n19 vss ${nmos} ${width}
${prefix}28 n15 vb2 n25 vss ${nmos} ${width}
C29 n21 n22 1p
C30 n23 n10 1p
C31 vout1 n18 1p
C32 vout1 n19 1p
R33 n22 vout1 10k
R34 n23 vout1 10k
.ends sky_at_0881
