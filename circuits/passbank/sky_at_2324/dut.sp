* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2324 ib1 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vref1 vss
${prefix}1 n22 n25 n14 n19 ${pmos} ${mir}
${prefix}2 n23 vref1 n14 n19 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n17 vb3 n21 vdd ${pmos} ${mir}
${prefix}5 n15 vb3 n20 vdd ${pmos} ${mir}
${prefix}6 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n23 vb2 vss vss ${nmos} ${width}
${prefix}9 n22 vb2 vss vss ${nmos} ${width}
${prefix}10 n17 n12 n23 vss ${nmos} ${width}
${prefix}11 n15 n12 n22 vss ${nmos} ${width}
${prefix}12 n27 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n27 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n16 vss vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n16 n13 vdd vdd ${pmos} ${mir}
R22 vout1 vss 10k
R23 n26 vss 10k
R24 n25 vss 10k
R25 vout1 n25 10k
C26 vout1 n26 1p
${prefix}27 n24 n17 vss vss ${nmos} ${width}
${prefix}28 n20 n15 ib1 ib1 ${nmos} ${width}
${prefix}29 vdd n18 n24 vss ${nmos} ${width}
${prefix}30 n17 n17 vss vss ${nmos} ${width}
${prefix}31 vin1 n24 vout1 vout1 ${nmos} ${width}
${prefix}32 vss ib1 n24 vss ${pmos} ${mir}
${prefix}33 n24 n20 vdd vdd ${pmos} ${mir}
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}35 n17 n15 n18 vdd ${pmos} ${mir}
${prefix}36 n18 vb6 vdd vdd ${pmos} ${mir}
.ends sky_at_2324
