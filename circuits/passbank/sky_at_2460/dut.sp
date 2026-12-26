* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2460 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n12 n10 vin1 vin1 ${pmos} ${mir}
${prefix}2 n11 n10 vin1 vin1 ${pmos} ${mir}
${prefix}3 n29 vb1 n12 vin1 ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vin1 ${pmos} ${mir}
${prefix}5 n15 vref1 n16 n22 ${pmos} ${mir}
${prefix}6 n17 n28 n16 n22 ${pmos} ${mir}
${prefix}7 n16 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}8 n23 n15 vss vss ${nmos} ${width}
${prefix}9 n24 n17 vss vss ${nmos} ${width}
${prefix}10 n25 n15 vss vss ${nmos} ${width}
${prefix}11 n21 n17 vss vss ${nmos} ${width}
${prefix}12 n29 n13 n23 vss ${nmos} ${width}
${prefix}13 n10 n13 n24 vss ${nmos} ${width}
${prefix}14 n15 n13 n25 vss ${nmos} ${width}
${prefix}15 n17 n13 n21 vss ${nmos} ${width}
${prefix}16 n30 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n30 vss ${nmos} ${width}
${prefix}18 n13 n14 vin1 vin1 ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}22 vb3 n14 vin1 vin1 ${pmos} ${mir}
${prefix}23 vout1 n27 vin1 vin1 ${pmos} ${mir}
${prefix}24 n27 n26 vin1 vin1 ${pmos} ${mir}
${prefix}25 n26 n26 vin1 vin1 ${pmos} ${mir}
${prefix}26 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}27 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}28 n18 n19 vin1 vin1 ${pmos} ${mir}
${prefix}29 n15 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}30 n27 n15 vss vss ${nmos} ${width}
${prefix}31 n26 n29 vss vss ${nmos} ${width}
${prefix}32 n20 vb5 vss vss ${nmos} ${width}
${prefix}33 n19 vb6 n20 vss ${nmos} ${width}
${prefix}34 n21 n18 n20 vss ${nmos} ${width}
${prefix}35 n18 n29 vss vss ${nmos} ${width}
${prefix}36 n15 n15 vss vss ${nmos} ${width}
${prefix}37 n15 n29 vss vss ${nmos} ${width}
C38 vout1 n28 1p
C39 vout1 n29 1p
C40 n29 n18 1p
R41 n28 vss 10k
R42 vout1 n28 10k
.ends sky_at_2460
