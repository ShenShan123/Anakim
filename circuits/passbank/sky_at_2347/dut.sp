* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2347 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n12 n20 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n18 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n20 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n21 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n21 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb2 vdd vdd ${pmos} ${mir}
R20 vout1 vss 10k
R21 n19 vss 10k
R22 n18 vss 10k
R23 vout1 n18 10k
C24 vout1 n19 1p
${prefix}25 n17 n13 vss vss ${nmos} ${width}
${prefix}26 n16 n12 ib1 ib1 ${nmos} ${width}
${prefix}27 vdd n14 n17 vss ${nmos} ${width}
${prefix}28 n13 n13 vss vss ${nmos} ${width}
${prefix}29 vin1 n17 vout1 vout1 ${nmos} ${width}
${prefix}30 vss ib1 n17 vss ${pmos} ${mir}
${prefix}31 n17 n16 vdd vdd ${pmos} ${mir}
${prefix}32 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}33 n13 n12 n14 vdd ${pmos} ${mir}
${prefix}34 n14 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2347
