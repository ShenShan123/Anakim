* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2273 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n12 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n20 vss ${nmos} ${width}
${prefix}10 n13 n10 n19 vss ${nmos} ${width}
${prefix}11 n16 vref1 n15 vss ${nmos} ${width}
${prefix}12 n12 n25 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n9 vss vss ${nmos} ${width}
${prefix}15 n19 n9 vss vss ${nmos} ${width}
${prefix}16 n27 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n27 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 n11 vss 10k
${prefix}20 n11 n11 vdd vdd ${pmos} ${mir}
R21 vout1 vss 10k
R22 n26 vss 10k
R23 n25 vss 10k
R24 vout1 n25 10k
C25 vout1 n26 1p
${prefix}26 n18 n14 vss vss ${nmos} ${width}
${prefix}27 n17 n13 ib1 ib1 ${nmos} ${width}
${prefix}28 vdd n15 n18 vss ${nmos} ${width}
${prefix}29 n14 n14 vss vss ${nmos} ${width}
${prefix}30 vin1 n18 vout1 vout1 ${nmos} ${width}
${prefix}31 vss ib1 n18 vss ${pmos} ${mir}
${prefix}32 n18 n17 vdd vdd ${pmos} ${mir}
${prefix}33 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}34 n14 n13 n15 vdd ${pmos} ${mir}
${prefix}35 n15 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2273
