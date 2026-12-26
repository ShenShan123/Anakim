* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2350 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n13 n21 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n14 vss ${nmos} ${width}
${prefix}4 n11 n19 n14 vss ${nmos} ${width}
${prefix}5 n14 n9 vss vss ${nmos} ${width}
${prefix}6 n21 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n22 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n22 vdd vdd ${pmos} ${mir}
${prefix}15 n22 n22 vdd vdd ${pmos} ${mir}
R16 n10 vss 10k
${prefix}17 vb2 n12 n10 vss ${nmos} ${width}
${prefix}18 n12 n10 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n12 vb2 vdd vdd ${pmos} ${mir}
R21 vout1 vss 10k
R22 n20 vss 10k
R23 n19 vss 10k
R24 vout1 n19 10k
C25 vout1 n20 1p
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
.ends sky_at_2350
