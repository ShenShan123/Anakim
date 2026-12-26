* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2592 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n24 n19 n17 n21 ${pmos} ${mir}
${prefix}2 n25 vref1 n17 n21 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb3 n23 vdd ${pmos} ${mir}
${prefix}5 n26 vb3 n22 vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n25 vb2 vss vss ${nmos} ${width}
${prefix}9 n24 vb2 vss vss ${nmos} ${width}
${prefix}10 n18 n15 n25 vss ${nmos} ${width}
${prefix}11 n26 n15 n24 vss ${nmos} ${width}
${prefix}12 n27 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 n27 vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb4 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n16 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n26 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}27 n17 vb5 vdd vdd ${pmos} ${mir}
${prefix}28 n20 vb7 vss vss ${nmos} ${width}
${prefix}29 n17 vb6 n20 vss ${nmos} ${width}
R30 n19 vss 10k
R31 vout1 n19 10k
C32 n26 vss 1p
C33 n17 vout1 1p
.ends sky_at_2592
