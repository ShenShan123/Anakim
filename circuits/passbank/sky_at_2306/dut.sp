* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2306 ib1 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vref1 vss
${prefix}1 n23 n15 vss vss ${nmos} ${width}
${prefix}2 n20 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n23 vss ${nmos} ${width}
${prefix}4 n16 n13 n20 vss ${nmos} ${width}
${prefix}5 n25 vref1 n12 vss ${nmos} ${width}
${prefix}6 n22 n26 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n22 vdd ${pmos} ${mir}
${prefix}9 n16 vb3 n25 vdd ${pmos} ${mir}
${prefix}10 n25 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n28 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n28 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n17 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n14 vdd vdd ${pmos} ${mir}
R22 vout1 vss 10k
R23 n27 vss 10k
R24 n26 vss 10k
R25 vout1 n26 10k
C26 vout1 n27 1p
${prefix}27 n24 n18 vss vss ${nmos} ${width}
${prefix}28 n21 n16 ib1 ib1 ${nmos} ${width}
${prefix}29 vdd n19 n24 vss ${nmos} ${width}
${prefix}30 n18 n18 vss vss ${nmos} ${width}
${prefix}31 vin1 n24 vout1 vout1 ${nmos} ${width}
${prefix}32 vss ib1 n24 vss ${pmos} ${mir}
${prefix}33 n24 n21 vdd vdd ${pmos} ${mir}
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}35 n18 n16 n19 vdd ${pmos} ${mir}
${prefix}36 n19 vb6 vdd vdd ${pmos} ${mir}
.ends sky_at_2306
