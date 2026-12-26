* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2526 vb1 vb2 vb3 vb4 vin1 vout1 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n20 n21 vss vss ${nmos} ${width}
${prefix}3 n14 n19 n12 vss ${nmos} ${width}
${prefix}4 n11 vref1 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n21 n11 vin1 vin1 ${pmos} ${mir}
${prefix}7 n20 n14 vin1 vin1 ${pmos} ${mir}
${prefix}8 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}9 n11 n11 vin1 vin1 ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n22 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n9 n22 vin1 vin1 ${pmos} ${mir}
${prefix}15 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n8 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n8 vin1 vin1 ${pmos} ${mir}
R19 vin1 n10 10k
R20 vin1 n8 10k
${prefix}21 vout1 n18 vin1 vin1 ${pmos} ${mir}
${prefix}22 n18 n17 vin1 vin1 ${pmos} ${mir}
${prefix}23 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}25 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}26 n13 n14 vin1 vin1 ${pmos} ${mir}
${prefix}27 n11 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}28 n18 n11 vss vss ${nmos} ${width}
${prefix}29 n17 n20 vss vss ${nmos} ${width}
${prefix}30 n15 vb2 vss vss ${nmos} ${width}
${prefix}31 n14 vb3 n15 vss ${nmos} ${width}
${prefix}32 n16 n13 n15 vss ${nmos} ${width}
${prefix}33 n13 n20 vss vss ${nmos} ${width}
${prefix}34 n11 n11 vss vss ${nmos} ${width}
${prefix}35 n11 n20 vss vss ${nmos} ${width}
C36 vout1 n19 1p
C37 vout1 n20 1p
C38 n20 n13 1p
R39 n19 vss 10k
R40 vout1 n19 10k
.ends sky_at_2526
