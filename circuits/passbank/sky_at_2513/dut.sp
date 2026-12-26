* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2513 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n22 n22 vss vss ${nmos} ${width}
${prefix}2 n21 n22 vss vss ${nmos} ${width}
${prefix}3 n15 n20 n13 vss ${nmos} ${width}
${prefix}4 n11 vref1 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n22 n11 vin1 vin1 ${pmos} ${mir}
${prefix}7 n21 n15 vin1 vin1 ${pmos} ${mir}
${prefix}8 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}9 n11 n11 vin1 vin1 ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vin1 vin1 ${pmos} ${mir}
${prefix}12 n10 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n12 vss vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vin1 vin1 ${pmos} ${mir}
${prefix}17 vb2 n10 vin1 vin1 ${pmos} ${mir}
${prefix}18 n12 n10 vin1 vin1 ${pmos} ${mir}
${prefix}19 vout1 n19 vin1 vin1 ${pmos} ${mir}
${prefix}20 n19 n18 vin1 vin1 ${pmos} ${mir}
${prefix}21 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}22 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}23 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}24 n14 n15 vin1 vin1 ${pmos} ${mir}
${prefix}25 n11 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}26 n19 n11 vss vss ${nmos} ${width}
${prefix}27 n18 n21 vss vss ${nmos} ${width}
${prefix}28 n16 vb5 vss vss ${nmos} ${width}
${prefix}29 n15 vb3 n16 vss ${nmos} ${width}
${prefix}30 n17 n14 n16 vss ${nmos} ${width}
${prefix}31 n14 n21 vss vss ${nmos} ${width}
${prefix}32 n11 n11 vss vss ${nmos} ${width}
${prefix}33 n11 n21 vss vss ${nmos} ${width}
C34 vout1 n20 1p
C35 vout1 n21 1p
C36 n21 n14 1p
R37 n20 vss 10k
R38 vout1 n20 10k
.ends sky_at_2513
