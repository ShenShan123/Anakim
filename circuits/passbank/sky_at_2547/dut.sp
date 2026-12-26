* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2547 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n17 vb1 n27 vdd ${pmos} ${mir}
${prefix}2 n21 vb1 n26 vdd ${pmos} ${mir}
${prefix}3 n14 vb1 n25 vdd ${pmos} ${mir}
${prefix}4 n28 vb1 n24 vdd ${pmos} ${mir}
${prefix}5 n27 n17 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n15 n23 vss ${nmos} ${width}
${prefix}10 n28 n15 n22 vss ${nmos} ${width}
${prefix}11 n21 vref1 n18 vss ${nmos} ${width}
${prefix}12 n17 n19 n18 vss ${nmos} ${width}
${prefix}13 n18 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n14 vss vss ${nmos} ${width}
${prefix}15 n22 n14 vss vss ${nmos} ${width}
${prefix}16 n29 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n29 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n10 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n10 n10 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}29 n20 n28 vout1 vdd ${pmos} ${mir}
${prefix}30 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}31 n17 vb4 vdd vdd ${pmos} ${mir}
${prefix}32 n20 vb6 vss vss ${nmos} ${width}
${prefix}33 n17 vb5 n20 vss ${nmos} ${width}
R34 n19 vss 10k
R35 vout1 n19 10k
C36 n28 vss 1p
C37 n17 vout1 1p
.ends sky_at_2547
