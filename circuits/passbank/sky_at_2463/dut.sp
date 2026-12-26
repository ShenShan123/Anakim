* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2463 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n11 n9 vin1 vin1 ${pmos} ${mir}
${prefix}2 n10 n9 vin1 vin1 ${pmos} ${mir}
${prefix}3 n29 vb1 n11 vin1 ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vin1 ${pmos} ${mir}
${prefix}5 n14 vref1 n15 n21 ${pmos} ${mir}
${prefix}6 n16 n27 n15 n21 ${pmos} ${mir}
${prefix}7 n15 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}8 n22 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n16 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n20 n16 vss vss ${nmos} ${width}
${prefix}12 n29 n12 n22 vss ${nmos} ${width}
${prefix}13 n9 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n16 n12 n20 vss ${nmos} ${width}
${prefix}16 n30 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n30 vss ${nmos} ${width}
${prefix}18 n12 n13 vin1 vin1 ${pmos} ${mir}
R19 vin1 n28 10k
R20 n13 vss 10k
${prefix}21 n13 n13 n28 vin1 ${pmos} ${mir}
${prefix}22 vout1 n26 vin1 vin1 ${pmos} ${mir}
${prefix}23 n26 n25 vin1 vin1 ${pmos} ${mir}
${prefix}24 n25 n25 vin1 vin1 ${pmos} ${mir}
${prefix}25 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}26 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}27 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}29 n26 n14 vss vss ${nmos} ${width}
${prefix}30 n25 n29 vss vss ${nmos} ${width}
${prefix}31 n19 vb5 vss vss ${nmos} ${width}
${prefix}32 n18 vb3 n19 vss ${nmos} ${width}
${prefix}33 n20 n17 n19 vss ${nmos} ${width}
${prefix}34 n17 n29 vss vss ${nmos} ${width}
${prefix}35 n14 n14 vss vss ${nmos} ${width}
${prefix}36 n14 n29 vss vss ${nmos} ${width}
C37 vout1 n27 1p
C38 vout1 n29 1p
C39 n29 n17 1p
R40 n27 vss 10k
R41 vout1 n27 10k
.ends sky_at_2463
