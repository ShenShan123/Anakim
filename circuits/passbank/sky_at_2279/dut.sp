* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2279 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n14 vb1 n27 vdd ${pmos} ${mir}
${prefix}2 n19 vb1 n26 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n25 vdd ${pmos} ${mir}
${prefix}4 n15 vb1 n24 vdd ${pmos} ${mir}
${prefix}5 n27 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n23 vss ${nmos} ${width}
${prefix}10 n15 n12 n22 vss ${nmos} ${width}
${prefix}11 n19 vref1 n18 vss ${nmos} ${width}
${prefix}12 n14 n28 n18 vss ${nmos} ${width}
${prefix}13 n18 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n11 vss vss ${nmos} ${width}
${prefix}15 n22 n11 vss vss ${nmos} ${width}
${prefix}16 n30 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n30 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n16 vss vss ${nmos} ${width}
${prefix}22 n16 n16 vss vss ${nmos} ${width}
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n16 n13 vdd vdd ${pmos} ${mir}
R26 vout1 vss 10k
R27 n29 vss 10k
R28 n28 vss 10k
R29 vout1 n28 10k
C30 vout1 n29 1p
${prefix}31 n21 n17 vss vss ${nmos} ${width}
${prefix}32 n20 n15 ib1 ib1 ${nmos} ${width}
${prefix}33 vdd n18 n21 vss ${nmos} ${width}
${prefix}34 n17 n17 vss vss ${nmos} ${width}
${prefix}35 vin1 n21 vout1 vout1 ${nmos} ${width}
${prefix}36 vss ib1 n21 vss ${pmos} ${mir}
${prefix}37 n21 n20 vdd vdd ${pmos} ${mir}
${prefix}38 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}39 n17 n15 n18 vdd ${pmos} ${mir}
${prefix}40 n18 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2279
