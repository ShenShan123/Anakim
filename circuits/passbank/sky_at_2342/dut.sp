* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2342 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n22 n22 vss vss ${nmos} ${width}
${prefix}2 n13 n22 vss vss ${nmos} ${width}
${prefix}3 n17 vref1 n15 vss ${nmos} ${width}
${prefix}4 n12 n20 n15 vss ${nmos} ${width}
${prefix}5 n15 n10 vss vss ${nmos} ${width}
${prefix}6 n22 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n14 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 n11 n14 vss ${nmos} ${width}
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n11 vb2 vdd vdd ${pmos} ${mir}
R21 vout1 vss 10k
R22 n21 vss 10k
R23 n20 vss 10k
R24 vout1 n20 10k
C25 vout1 n21 1p
${prefix}26 n19 n15 vss vss ${nmos} ${width}
${prefix}27 n18 n13 ib1 ib1 ${nmos} ${width}
${prefix}28 vdd n16 n19 vss ${nmos} ${width}
${prefix}29 n15 n15 vss vss ${nmos} ${width}
${prefix}30 vin1 n19 vout1 vout1 ${nmos} ${width}
${prefix}31 vss ib1 n19 vss ${pmos} ${mir}
${prefix}32 n19 n18 vdd vdd ${pmos} ${mir}
${prefix}33 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}34 n15 n13 n16 vdd ${pmos} ${mir}
${prefix}35 n16 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2342
