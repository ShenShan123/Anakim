* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2322 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n24 n27 n17 n21 ${pmos} ${mir}
${prefix}2 n25 vref1 n17 n21 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n19 vb3 n23 vdd ${pmos} ${mir}
${prefix}5 n18 vb3 n22 vdd ${pmos} ${mir}
${prefix}6 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n25 vb2 vss vss ${nmos} ${width}
${prefix}9 n24 vb2 vss vss ${nmos} ${width}
${prefix}10 n19 n15 n25 vss ${nmos} ${width}
${prefix}11 n18 n15 n24 vss ${nmos} ${width}
${prefix}12 n29 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 n29 vss ${nmos} ${width}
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
R25 vout1 vss 10k
R26 n28 vss 10k
R27 n27 vss 10k
R28 vout1 n27 10k
C29 vout1 n28 1p
${prefix}30 n26 n19 vss vss ${nmos} ${width}
${prefix}31 n22 n18 ib1 ib1 ${nmos} ${width}
${prefix}32 vdd n20 n26 vss ${nmos} ${width}
${prefix}33 n19 n19 vss vss ${nmos} ${width}
${prefix}34 vin1 n26 vout1 vout1 ${nmos} ${width}
${prefix}35 vss ib1 n26 vss ${pmos} ${mir}
${prefix}36 n26 n22 vdd vdd ${pmos} ${mir}
${prefix}37 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}38 n19 n18 n20 vdd ${pmos} ${mir}
${prefix}39 n20 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2322
