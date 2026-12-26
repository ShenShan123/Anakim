* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2288 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n17 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n28 n17 n23 ${pmos} ${mir}
${prefix}6 n19 vref1 n17 n23 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n16 vss vss ${nmos} ${width}
${prefix}9 n26 n19 vss vss ${nmos} ${width}
${prefix}10 n27 n16 vss vss ${nmos} ${width}
${prefix}11 n22 n19 vss vss ${nmos} ${width}
${prefix}12 n17 n14 n24 vss ${nmos} ${width}
${prefix}13 n11 n14 n26 vss ${nmos} ${width}
${prefix}14 n16 n14 n27 vss ${nmos} ${width}
${prefix}15 n19 n14 n22 vss ${nmos} ${width}
${prefix}16 n30 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n30 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n18 vss vss ${nmos} ${width}
${prefix}22 n18 n18 vss vss ${nmos} ${width}
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n18 n15 vdd vdd ${pmos} ${mir}
R26 vout1 vss 10k
R27 n29 vss 10k
R28 n28 vss 10k
R29 vout1 n28 10k
C30 vout1 n29 1p
${prefix}31 n25 n19 vss vss ${nmos} ${width}
${prefix}32 n21 n17 ib1 ib1 ${nmos} ${width}
${prefix}33 vdd n20 n25 vss ${nmos} ${width}
${prefix}34 n19 n19 vss vss ${nmos} ${width}
${prefix}35 vin1 n25 vout1 vout1 ${nmos} ${width}
${prefix}36 vss ib1 n25 vss ${pmos} ${mir}
${prefix}37 n25 n21 vdd vdd ${pmos} ${mir}
${prefix}38 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}39 n19 n17 n20 vdd ${pmos} ${mir}
${prefix}40 n20 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2288
