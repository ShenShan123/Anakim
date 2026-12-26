* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2303 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n22 n14 vss vss ${nmos} ${width}
${prefix}2 n19 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n22 vss ${nmos} ${width}
${prefix}4 n15 n12 n19 vss ${nmos} ${width}
${prefix}5 n24 vref1 n11 vss ${nmos} ${width}
${prefix}6 n21 n25 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n21 vdd ${pmos} ${mir}
${prefix}9 n15 vb3 n24 vdd ${pmos} ${mir}
${prefix}10 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n27 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n27 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n13 vdd vdd ${pmos} ${mir}
R17 n16 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n13 vb4 n16 vss ${nmos} ${width}
R20 vout1 vss 10k
R21 n26 vss 10k
R22 n25 vss 10k
R23 vout1 n25 10k
C24 vout1 n26 1p
${prefix}25 n23 n17 vss vss ${nmos} ${width}
${prefix}26 n20 n15 ib1 ib1 ${nmos} ${width}
${prefix}27 vdd n18 n23 vss ${nmos} ${width}
${prefix}28 n17 n17 vss vss ${nmos} ${width}
${prefix}29 vin1 n23 vout1 vout1 ${nmos} ${width}
${prefix}30 vss ib1 n23 vss ${pmos} ${mir}
${prefix}31 n23 n20 vdd vdd ${pmos} ${mir}
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}33 n17 n15 n18 vdd ${pmos} ${mir}
${prefix}34 n18 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2303
