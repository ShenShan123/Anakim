* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2558 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n28 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n21 n18 n24 ${pmos} ${mir}
${prefix}6 n20 vref1 n18 n24 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n16 vss vss ${nmos} ${width}
${prefix}9 n26 n20 vss vss ${nmos} ${width}
${prefix}10 n27 n16 vss vss ${nmos} ${width}
${prefix}11 n23 n20 vss vss ${nmos} ${width}
${prefix}12 n28 n14 n25 vss ${nmos} ${width}
${prefix}13 n11 n14 n26 vss ${nmos} ${width}
${prefix}14 n16 n14 n27 vss ${nmos} ${width}
${prefix}15 n20 n14 n23 vss ${nmos} ${width}
${prefix}16 n29 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n29 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n19 vss vss ${nmos} ${width}
${prefix}22 n19 n19 vss vss ${nmos} ${width}
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n22 n28 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}28 n17 vb5 vdd vdd ${pmos} ${mir}
${prefix}29 n22 vb7 vss vss ${nmos} ${width}
${prefix}30 n17 vb6 n22 vss ${nmos} ${width}
R31 n21 vss 10k
R32 vout1 n21 10k
C33 n28 vss 1p
C34 n17 vout1 1p
.ends sky_at_2558
