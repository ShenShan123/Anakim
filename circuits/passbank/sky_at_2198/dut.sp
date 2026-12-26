* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2198 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n15 n24 n16 n20 ${pmos} ${mir}
${prefix}6 n18 vref1 n16 n20 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n15 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n15 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n12 n13 n21 vss ${nmos} ${width}
${prefix}13 n9 n13 n22 vss ${nmos} ${width}
${prefix}14 n15 n13 n23 vss ${nmos} ${width}
${prefix}15 n18 n13 n19 vss ${nmos} ${width}
${prefix}16 n25 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n25 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n17 vss vss ${nmos} ${width}
${prefix}22 n17 n17 vss vss ${nmos} ${width}
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 n12 vout1 vout1 ${nmos} ${width}
R27 n15 vss 10k
R28 n24 vss 10k
R29 vout1 n24 10k
C30 vout1 n15 1p
.ends sky_at_2198
