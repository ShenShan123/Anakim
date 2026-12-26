* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2522 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n23 n23 vss vss ${nmos} ${width}
${prefix}2 n22 n23 vss vss ${nmos} ${width}
${prefix}3 n16 n21 n14 vss ${nmos} ${width}
${prefix}4 n12 vref1 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n23 n12 vin1 vin1 ${pmos} ${mir}
${prefix}7 n22 n16 vin1 vin1 ${pmos} ${mir}
${prefix}8 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}9 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n13 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 n11 n13 vss ${nmos} ${width}
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 n9 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}19 vb2 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}20 n11 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}21 vout1 n20 vin1 vin1 ${pmos} ${mir}
${prefix}22 n20 n19 vin1 vin1 ${pmos} ${mir}
${prefix}23 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}24 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}25 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}26 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}27 n12 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}28 n20 n12 vss vss ${nmos} ${width}
${prefix}29 n19 n22 vss vss ${nmos} ${width}
${prefix}30 n17 vb5 vss vss ${nmos} ${width}
${prefix}31 n16 vb3 n17 vss ${nmos} ${width}
${prefix}32 n18 n15 n17 vss ${nmos} ${width}
${prefix}33 n15 n22 vss vss ${nmos} ${width}
${prefix}34 n12 n12 vss vss ${nmos} ${width}
${prefix}35 n12 n22 vss vss ${nmos} ${width}
C36 vout1 n21 1p
C37 vout1 n22 1p
C38 n22 n15 1p
R39 n21 vss 10k
R40 vout1 n21 10k
.ends sky_at_2522
