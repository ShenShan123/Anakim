* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2304 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n25 n18 vss vss ${nmos} ${width}
${prefix}2 n22 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n16 n25 vss ${nmos} ${width}
${prefix}4 n19 n16 n22 vss ${nmos} ${width}
${prefix}5 n27 vref1 n15 vss ${nmos} ${width}
${prefix}6 n24 n28 n15 vss ${nmos} ${width}
${prefix}7 n15 vb2 vss vss ${nmos} ${width}
${prefix}8 n18 vb3 n24 vdd ${pmos} ${mir}
${prefix}9 n19 vb3 n27 vdd ${pmos} ${mir}
${prefix}10 n27 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n30 n16 vss vss ${nmos} ${width}
${prefix}13 n16 n16 n30 vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb4 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n17 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
R25 vout1 vss 10k
R26 n29 vss 10k
R27 n28 vss 10k
R28 vout1 n28 10k
C29 vout1 n29 1p
${prefix}30 n26 n20 vss vss ${nmos} ${width}
${prefix}31 n23 n19 ib1 ib1 ${nmos} ${width}
${prefix}32 vdd n21 n26 vss ${nmos} ${width}
${prefix}33 n20 n20 vss vss ${nmos} ${width}
${prefix}34 vin1 n26 vout1 vout1 ${nmos} ${width}
${prefix}35 vss ib1 n26 vss ${pmos} ${mir}
${prefix}36 n26 n23 vdd vdd ${pmos} ${mir}
${prefix}37 n23 n23 vdd vdd ${pmos} ${mir}
${prefix}38 n20 n19 n21 vdd ${pmos} ${mir}
${prefix}39 n21 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2304
