* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2298 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n21 n14 vss vss ${nmos} ${width}
${prefix}2 n18 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n21 vss ${nmos} ${width}
${prefix}4 n15 n12 n18 vss ${nmos} ${width}
${prefix}5 n23 vref1 n11 vss ${nmos} ${width}
${prefix}6 n20 n24 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n20 vdd ${pmos} ${mir}
${prefix}9 n15 vb3 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n26 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n26 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n13 vdd vdd ${pmos} ${mir}
R19 vout1 vss 10k
R20 n25 vss 10k
R21 n24 vss 10k
R22 vout1 n24 10k
C23 vout1 n25 1p
${prefix}24 n22 n16 vss vss ${nmos} ${width}
${prefix}25 n19 n15 ib1 ib1 ${nmos} ${width}
${prefix}26 vdd n17 n22 vss ${nmos} ${width}
${prefix}27 n16 n16 vss vss ${nmos} ${width}
${prefix}28 vin1 n22 vout1 vout1 ${nmos} ${width}
${prefix}29 vss ib1 n22 vss ${pmos} ${mir}
${prefix}30 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}32 n16 n15 n17 vdd ${pmos} ${mir}
${prefix}33 n17 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2298
