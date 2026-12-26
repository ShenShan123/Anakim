* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2277 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n17 vb1 n29 vdd ${pmos} ${mir}
${prefix}2 n21 vb1 n28 vdd ${pmos} ${mir}
${prefix}3 n14 vb1 n27 vdd ${pmos} ${mir}
${prefix}4 n18 vb1 n26 vdd ${pmos} ${mir}
${prefix}5 n29 n17 vdd vdd ${pmos} ${mir}
${prefix}6 n28 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n27 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n15 n25 vss ${nmos} ${width}
${prefix}10 n18 n15 n24 vss ${nmos} ${width}
${prefix}11 n21 vref1 n20 vss ${nmos} ${width}
${prefix}12 n17 n30 n20 vss ${nmos} ${width}
${prefix}13 n20 vb2 vss vss ${nmos} ${width}
${prefix}14 n25 n14 vss vss ${nmos} ${width}
${prefix}15 n24 n14 vss vss ${nmos} ${width}
${prefix}16 n32 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n32 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n10 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n10 n10 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
R29 vout1 vss 10k
R30 n31 vss 10k
R31 n30 vss 10k
R32 vout1 n30 10k
C33 vout1 n31 1p
${prefix}34 n23 n19 vss vss ${nmos} ${width}
${prefix}35 n22 n18 ib1 ib1 ${nmos} ${width}
${prefix}36 vdd n20 n23 vss ${nmos} ${width}
${prefix}37 n19 n19 vss vss ${nmos} ${width}
${prefix}38 vin1 n23 vout1 vout1 ${nmos} ${width}
${prefix}39 vss ib1 n23 vss ${pmos} ${mir}
${prefix}40 n23 n22 vdd vdd ${pmos} ${mir}
${prefix}41 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}42 n19 n18 n20 vdd ${pmos} ${mir}
${prefix}43 n20 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2277
