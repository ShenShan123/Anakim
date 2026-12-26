* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2299 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n22 n15 vss vss ${nmos} ${width}
${prefix}2 n19 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n22 vss ${nmos} ${width}
${prefix}4 n16 n13 n19 vss ${nmos} ${width}
${prefix}5 n24 vref1 n12 vss ${nmos} ${width}
${prefix}6 n21 n25 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n21 vdd ${pmos} ${mir}
${prefix}9 n16 vb3 n24 vdd ${pmos} ${mir}
${prefix}10 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n27 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n27 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb4 vss vss ${nmos} ${width}
${prefix}16 n11 vb4 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n14 vdd vdd ${pmos} ${mir}
R19 vb4 n11 10k
R20 vout1 vss 10k
R21 n26 vss 10k
R22 n25 vss 10k
R23 vout1 n25 10k
C24 vout1 n26 1p
${prefix}25 n23 n17 vss vss ${nmos} ${width}
${prefix}26 n20 n16 ib1 ib1 ${nmos} ${width}
${prefix}27 vdd n18 n23 vss ${nmos} ${width}
${prefix}28 n17 n17 vss vss ${nmos} ${width}
${prefix}29 vin1 n23 vout1 vout1 ${nmos} ${width}
${prefix}30 vss ib1 n23 vss ${pmos} ${mir}
${prefix}31 n23 n20 vdd vdd ${pmos} ${mir}
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}33 n17 n16 n18 vdd ${pmos} ${mir}
${prefix}34 n18 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2299
