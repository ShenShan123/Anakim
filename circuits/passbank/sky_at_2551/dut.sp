* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2551 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n27 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n20 n18 n23 ${pmos} ${mir}
${prefix}6 n19 vref1 n18 n23 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n16 vss vss ${nmos} ${width}
${prefix}9 n25 n19 vss vss ${nmos} ${width}
${prefix}10 n26 n16 vss vss ${nmos} ${width}
${prefix}11 n22 n19 vss vss ${nmos} ${width}
${prefix}12 n27 n14 n24 vss ${nmos} ${width}
${prefix}13 n11 n14 n25 vss ${nmos} ${width}
${prefix}14 n16 n14 n26 vss ${nmos} ${width}
${prefix}15 n19 n14 n22 vss ${nmos} ${width}
${prefix}16 n28 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n28 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n15 vdd vdd ${pmos} ${mir}
R23 vb3 n10 10k
${prefix}24 n21 n27 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}26 n17 vb4 vdd vdd ${pmos} ${mir}
${prefix}27 n21 vb6 vss vss ${nmos} ${width}
${prefix}28 n17 vb5 n21 vss ${nmos} ${width}
R29 n20 vss 10k
R30 vout1 n20 10k
C31 n27 vss 1p
C32 n17 vout1 1p
.ends sky_at_2551
