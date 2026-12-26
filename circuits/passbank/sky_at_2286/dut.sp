* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2286 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n18 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n17 n28 n18 n23 ${pmos} ${mir}
${prefix}6 n19 vref1 n18 n23 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n17 vss vss ${nmos} ${width}
${prefix}9 n26 n19 vss vss ${nmos} ${width}
${prefix}10 n27 n17 vss vss ${nmos} ${width}
${prefix}11 n22 n19 vss vss ${nmos} ${width}
${prefix}12 n18 n15 n24 vss ${nmos} ${width}
${prefix}13 n11 n15 n26 vss ${nmos} ${width}
${prefix}14 n17 n15 n27 vss ${nmos} ${width}
${prefix}15 n19 n15 n22 vss ${nmos} ${width}
${prefix}16 n30 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n30 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n13 vb3 vss ${nmos} ${width}
${prefix}20 n14 n10 n12 vss ${nmos} ${width}
${prefix}21 n13 n13 n12 vss ${nmos} ${width}
${prefix}22 n10 n10 n14 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n14 vss vss ${nmos} ${width}
${prefix}25 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
R29 vout1 vss 10k
R30 n29 vss 10k
R31 n28 vss 10k
R32 vout1 n28 10k
C33 vout1 n29 1p
${prefix}34 n25 n19 vss vss ${nmos} ${width}
${prefix}35 n21 n18 ib1 ib1 ${nmos} ${width}
${prefix}36 vdd n20 n25 vss ${nmos} ${width}
${prefix}37 n19 n19 vss vss ${nmos} ${width}
${prefix}38 vin1 n25 vout1 vout1 ${nmos} ${width}
${prefix}39 vss ib1 n25 vss ${pmos} ${mir}
${prefix}40 n25 n21 vdd vdd ${pmos} ${mir}
${prefix}41 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}42 n19 n18 n20 vdd ${pmos} ${mir}
${prefix}43 n20 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2286
