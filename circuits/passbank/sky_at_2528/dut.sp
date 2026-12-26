* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2528 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n22 n22 vss vss ${nmos} ${width}
${prefix}2 n21 n22 vss vss ${nmos} ${width}
${prefix}3 n15 n20 n13 vss ${nmos} ${width}
${prefix}4 n12 vref1 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n22 n12 vin1 vin1 ${pmos} ${mir}
${prefix}7 n21 n15 vin1 vin1 ${pmos} ${mir}
${prefix}8 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}9 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n23 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n10 n23 vin1 vin1 ${pmos} ${mir}
${prefix}15 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}16 vb2 n11 vss vss ${nmos} ${width}
${prefix}17 n9 n11 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}19 n11 vb2 vin1 vin1 ${pmos} ${mir}
R20 n11 n9 10k
${prefix}21 vout1 n19 vin1 vin1 ${pmos} ${mir}
${prefix}22 n19 n18 vin1 vin1 ${pmos} ${mir}
${prefix}23 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}24 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}25 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}26 n14 n15 vin1 vin1 ${pmos} ${mir}
${prefix}27 n12 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}28 n19 n12 vss vss ${nmos} ${width}
${prefix}29 n18 n21 vss vss ${nmos} ${width}
${prefix}30 n16 vb5 vss vss ${nmos} ${width}
${prefix}31 n15 vb3 n16 vss ${nmos} ${width}
${prefix}32 n17 n14 n16 vss ${nmos} ${width}
${prefix}33 n14 n21 vss vss ${nmos} ${width}
${prefix}34 n12 n12 vss vss ${nmos} ${width}
${prefix}35 n12 n21 vss vss ${nmos} ${width}
C36 vout1 n20 1p
C37 vout1 n21 1p
C38 n21 n14 1p
R39 n20 vss 10k
R40 vout1 n20 10k
.ends sky_at_2528
