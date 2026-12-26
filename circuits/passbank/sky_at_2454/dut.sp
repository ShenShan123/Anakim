* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2454 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n13 vb1 n24 vin1 ${pmos} ${mir}
${prefix}2 n16 vb1 n23 vin1 ${pmos} ${mir}
${prefix}3 n9 vb1 n22 vin1 ${pmos} ${mir}
${prefix}4 n27 vb1 n21 vin1 ${pmos} ${mir}
${prefix}5 n24 n13 vin1 vin1 ${pmos} ${mir}
${prefix}6 n23 n16 vin1 vin1 ${pmos} ${mir}
${prefix}7 n22 n13 vin1 vin1 ${pmos} ${mir}
${prefix}8 n21 n16 vin1 vin1 ${pmos} ${mir}
${prefix}9 n9 n10 n20 vss ${nmos} ${width}
${prefix}10 n27 n10 n19 vss ${nmos} ${width}
${prefix}11 n16 n25 n14 vss ${nmos} ${width}
${prefix}12 n13 vref1 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n9 vss vss ${nmos} ${width}
${prefix}15 n19 n9 vss vss ${nmos} ${width}
${prefix}16 n28 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n28 vss ${nmos} ${width}
${prefix}18 n10 n11 vin1 vin1 ${pmos} ${mir}
R19 vin1 n26 10k
R20 n11 vss 10k
${prefix}21 n11 n11 n26 vin1 ${pmos} ${mir}
${prefix}22 vout1 n23 vin1 vin1 ${pmos} ${mir}
${prefix}23 n23 n21 vin1 vin1 ${pmos} ${mir}
${prefix}24 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}25 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}26 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}27 n14 n15 vin1 vin1 ${pmos} ${mir}
${prefix}28 n12 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}29 n23 n12 vss vss ${nmos} ${width}
${prefix}30 n21 n27 vss vss ${nmos} ${width}
${prefix}31 n17 vb5 vss vss ${nmos} ${width}
${prefix}32 n15 vb3 n17 vss ${nmos} ${width}
${prefix}33 n18 n14 n17 vss ${nmos} ${width}
${prefix}34 n14 n27 vss vss ${nmos} ${width}
${prefix}35 n12 n12 vss vss ${nmos} ${width}
${prefix}36 n12 n27 vss vss ${nmos} ${width}
C37 vout1 n25 1p
C38 vout1 n27 1p
C39 n27 n14 1p
R40 n25 vss 10k
R41 vout1 n25 10k
.ends sky_at_2454
