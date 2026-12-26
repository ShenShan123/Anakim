* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2280 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n26 n16 n21 ${pmos} ${mir}
${prefix}6 n17 vref1 n16 n21 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n15 vss vss ${nmos} ${width}
${prefix}9 n24 n17 vss vss ${nmos} ${width}
${prefix}10 n25 n15 vss vss ${nmos} ${width}
${prefix}11 n20 n17 vss vss ${nmos} ${width}
${prefix}12 n16 n13 n22 vss ${nmos} ${width}
${prefix}13 n10 n13 n24 vss ${nmos} ${width}
${prefix}14 n15 n13 n25 vss ${nmos} ${width}
${prefix}15 n17 n13 n20 vss ${nmos} ${width}
${prefix}16 n28 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n28 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n14 vdd vdd ${pmos} ${mir}
R23 vout1 vss 10k
R24 n27 vss 10k
R25 n26 vss 10k
R26 vout1 n26 10k
C27 vout1 n27 1p
${prefix}28 n23 n17 vss vss ${nmos} ${width}
${prefix}29 n19 n16 ib1 ib1 ${nmos} ${width}
${prefix}30 vdd n18 n23 vss ${nmos} ${width}
${prefix}31 n17 n17 vss vss ${nmos} ${width}
${prefix}32 vin1 n23 vout1 vout1 ${nmos} ${width}
${prefix}33 vss ib1 n23 vss ${pmos} ${mir}
${prefix}34 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}36 n17 n16 n18 vdd ${pmos} ${mir}
${prefix}37 n18 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2280
