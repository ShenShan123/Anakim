* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2331 ib1 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n23 n23 vss vss ${nmos} ${width}
${prefix}2 n15 n23 vss vss ${nmos} ${width}
${prefix}3 n18 vref1 n16 vss ${nmos} ${width}
${prefix}4 n14 n21 n16 vss ${nmos} ${width}
${prefix}5 n16 n12 vss vss ${nmos} ${width}
${prefix}6 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb1 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
R22 vout1 vss 10k
R23 n22 vss 10k
R24 n21 vss 10k
R25 vout1 n21 10k
C26 vout1 n22 1p
${prefix}27 n20 n16 vss vss ${nmos} ${width}
${prefix}28 n19 n15 ib1 ib1 ${nmos} ${width}
${prefix}29 vdd n17 n20 vss ${nmos} ${width}
${prefix}30 n16 n16 vss vss ${nmos} ${width}
${prefix}31 vin1 n20 vout1 vout1 ${nmos} ${width}
${prefix}32 vss ib1 n20 vss ${pmos} ${mir}
${prefix}33 n20 n19 vdd vdd ${pmos} ${mir}
${prefix}34 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}35 n16 n15 n17 vdd ${pmos} ${mir}
${prefix}36 n17 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2331
