* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2455 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n14 vb1 n25 vin1 ${pmos} ${mir}
${prefix}2 n17 vb1 n24 vin1 ${pmos} ${mir}
${prefix}3 n10 vb1 n23 vin1 ${pmos} ${mir}
${prefix}4 n27 vb1 n22 vin1 ${pmos} ${mir}
${prefix}5 n25 n14 vin1 vin1 ${pmos} ${mir}
${prefix}6 n24 n17 vin1 vin1 ${pmos} ${mir}
${prefix}7 n23 n14 vin1 vin1 ${pmos} ${mir}
${prefix}8 n22 n17 vin1 vin1 ${pmos} ${mir}
${prefix}9 n10 n11 n21 vss ${nmos} ${width}
${prefix}10 n27 n11 n20 vss ${nmos} ${width}
${prefix}11 n17 n26 n15 vss ${nmos} ${width}
${prefix}12 n14 vref1 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n10 vss vss ${nmos} ${width}
${prefix}15 n20 n10 vss vss ${nmos} ${width}
${prefix}16 n28 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n28 vss ${nmos} ${width}
${prefix}18 n11 n12 vin1 vin1 ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n12 n14 vb3 vss ${nmos} ${width}
${prefix}21 n14 vb3 vss vss ${nmos} ${width}
${prefix}22 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}23 n14 n12 vin1 vin1 ${pmos} ${mir}
${prefix}24 vout1 n24 vin1 vin1 ${pmos} ${mir}
${prefix}25 n24 n22 vin1 vin1 ${pmos} ${mir}
${prefix}26 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}27 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}28 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}29 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}30 n13 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}31 n24 n13 vss vss ${nmos} ${width}
${prefix}32 n22 n27 vss vss ${nmos} ${width}
${prefix}33 n18 vb5 vss vss ${nmos} ${width}
${prefix}34 n16 vb6 n18 vss ${nmos} ${width}
${prefix}35 n19 n15 n18 vss ${nmos} ${width}
${prefix}36 n15 n27 vss vss ${nmos} ${width}
${prefix}37 n13 n13 vss vss ${nmos} ${width}
${prefix}38 n13 n27 vss vss ${nmos} ${width}
C39 vout1 n26 1p
C40 vout1 n27 1p
C41 n27 n15 1p
R42 n26 vss 10k
R43 vout1 n26 10k
.ends sky_at_2455
