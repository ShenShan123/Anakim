* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2548 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n14 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n19 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 n26 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n21 vss ${nmos} ${width}
${prefix}10 n26 n12 n20 vss ${nmos} ${width}
${prefix}11 n19 vref1 n16 vss ${nmos} ${width}
${prefix}12 n14 n17 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n11 vss vss ${nmos} ${width}
${prefix}15 n20 n11 vss vss ${nmos} ${width}
${prefix}16 n27 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n27 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vss vss ${nmos} ${width}
${prefix}20 n15 n10 vss vss ${nmos} ${width}
${prefix}21 n13 vb3 n15 vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n18 n26 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}28 n14 vb4 vdd vdd ${pmos} ${mir}
${prefix}29 n18 vb6 vss vss ${nmos} ${width}
${prefix}30 n14 vb5 n18 vss ${nmos} ${width}
R31 n17 vss 10k
R32 vout1 n17 10k
C33 n26 vss 1p
C34 n14 vout1 1p
.ends sky_at_2548
