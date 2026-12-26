* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2355 ib1 vb1 vb2 vdd vin1 vout1 vref1 vss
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
R16 n8 vss 10k
R17 vdd n10 10k
${prefix}18 n10 n10 n8 vss ${nmos} ${width}
R19 vout1 vss 10k
R20 n19 vss 10k
R21 n18 vss 10k
R22 vout1 n18 10k
C23 vout1 n19 1p
${prefix}24 n17 n13 vss vss ${nmos} ${width}
${prefix}25 n16 n12 ib1 ib1 ${nmos} ${width}
${prefix}26 vdd n14 n17 vss ${nmos} ${width}
${prefix}27 n13 n13 vss vss ${nmos} ${width}
${prefix}28 vin1 n17 vout1 vout1 ${nmos} ${width}
${prefix}29 vss ib1 n17 vss ${pmos} ${mir}
${prefix}30 n17 n16 vdd vdd ${pmos} ${mir}
${prefix}31 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}32 n13 n12 n14 vdd ${pmos} ${mir}
${prefix}33 n14 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2355
