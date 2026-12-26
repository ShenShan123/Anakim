* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2533 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n23 n23 vss vss ${nmos} ${width}
${prefix}2 n22 n23 vss vss ${nmos} ${width}
${prefix}3 n16 n21 n14 vss ${nmos} ${width}
${prefix}4 n12 vref1 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n23 n12 vin1 vin1 ${pmos} ${mir}
${prefix}7 n22 n16 vin1 vin1 ${pmos} ${mir}
${prefix}8 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}9 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n24 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n10 n24 vin1 vin1 ${pmos} ${mir}
${prefix}15 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}16 n9 n9 vss vss ${nmos} ${width}
${prefix}17 n13 n9 vss vss ${nmos} ${width}
${prefix}18 vb2 n11 n13 vss ${nmos} ${width}
${prefix}19 n11 n11 vss vss ${nmos} ${width}
${prefix}20 n9 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}21 vb2 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}22 n11 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}23 vout1 n20 vin1 vin1 ${pmos} ${mir}
${prefix}24 n20 n19 vin1 vin1 ${pmos} ${mir}
${prefix}25 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}26 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}27 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}28 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}29 n12 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}30 n20 n12 vss vss ${nmos} ${width}
${prefix}31 n19 n22 vss vss ${nmos} ${width}
${prefix}32 n17 vb5 vss vss ${nmos} ${width}
${prefix}33 n16 vb3 n17 vss ${nmos} ${width}
${prefix}34 n18 n15 n17 vss ${nmos} ${width}
${prefix}35 n15 n22 vss vss ${nmos} ${width}
${prefix}36 n12 n12 vss vss ${nmos} ${width}
${prefix}37 n12 n22 vss vss ${nmos} ${width}
C38 vout1 n21 1p
C39 vout1 n22 1p
C40 n22 n15 1p
R41 n21 vss 10k
R42 vout1 n21 10k
.ends sky_at_2533
