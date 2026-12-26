* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2556 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n28 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n17 n21 n19 n24 ${pmos} ${mir}
${prefix}6 n20 vref1 n19 n24 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n17 vss vss ${nmos} ${width}
${prefix}9 n26 n20 vss vss ${nmos} ${width}
${prefix}10 n27 n17 vss vss ${nmos} ${width}
${prefix}11 n23 n20 vss vss ${nmos} ${width}
${prefix}12 n28 n15 n25 vss ${nmos} ${width}
${prefix}13 n11 n15 n26 vss ${nmos} ${width}
${prefix}14 n17 n15 n27 vss ${nmos} ${width}
${prefix}15 n20 n15 n23 vss ${nmos} ${width}
${prefix}16 n29 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n29 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n13 vb3 vss ${nmos} ${width}
${prefix}20 n14 n10 n12 vss ${nmos} ${width}
${prefix}21 n13 n13 n12 vss ${nmos} ${width}
${prefix}22 n10 n10 n14 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n14 vss vss ${nmos} ${width}
${prefix}25 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}29 n22 n28 vout1 vdd ${pmos} ${mir}
${prefix}30 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}31 n18 vb4 vdd vdd ${pmos} ${mir}
${prefix}32 n22 vb6 vss vss ${nmos} ${width}
${prefix}33 n18 vb5 n22 vss ${nmos} ${width}
R34 n21 vss 10k
R35 vout1 n21 10k
C36 n28 vss 1p
C37 n18 vout1 1p
.ends sky_at_2556
