* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2196 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n16 n24 n17 n20 ${pmos} ${mir}
${prefix}6 n18 vref1 n17 n20 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n16 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n13 n14 n21 vss ${nmos} ${width}
${prefix}13 n9 n14 n22 vss ${nmos} ${width}
${prefix}14 n16 n14 n23 vss ${nmos} ${width}
${prefix}15 n18 n14 n19 vss ${nmos} ${width}
${prefix}16 n25 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n25 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n11 vb3 vss ${nmos} ${width}
${prefix}20 n12 n8 n10 vss ${nmos} ${width}
${prefix}21 n11 n11 n10 vss ${nmos} ${width}
${prefix}22 n8 n8 n12 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n12 vss vss ${nmos} ${width}
${prefix}25 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 vin1 n13 vout1 vout1 ${nmos} ${width}
R30 n16 vss 10k
R31 n24 vss 10k
R32 vout1 n24 10k
C33 vout1 n16 1p
.ends sky_at_2196
