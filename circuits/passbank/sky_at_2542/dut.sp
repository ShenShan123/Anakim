* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2542 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n14 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n25 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n20 vss ${nmos} ${width}
${prefix}10 n25 n12 n19 vss ${nmos} ${width}
${prefix}11 n18 vref1 n15 vss ${nmos} ${width}
${prefix}12 n14 n16 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n11 vss vss ${nmos} ${width}
${prefix}15 n19 n11 vss vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n13 vdd vdd ${pmos} ${mir}
R23 vb3 n10 10k
${prefix}24 n17 n25 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n14 vb4 vdd vdd ${pmos} ${mir}
${prefix}27 n17 vb6 vss vss ${nmos} ${width}
${prefix}28 n14 vb5 n17 vss ${nmos} ${width}
R29 n16 vss 10k
R30 vout1 n16 10k
C31 n25 vss 1p
C32 n14 vout1 1p
.ends sky_at_2542
