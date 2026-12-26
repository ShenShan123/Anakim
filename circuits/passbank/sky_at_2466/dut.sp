* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2466 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n14 n11 vin1 vin1 ${pmos} ${mir}
${prefix}2 n13 n11 vin1 vin1 ${pmos} ${mir}
${prefix}3 n31 vb1 n14 vin1 ${pmos} ${mir}
${prefix}4 n11 vb1 n13 vin1 ${pmos} ${mir}
${prefix}5 n17 vref1 n18 n24 ${pmos} ${mir}
${prefix}6 n19 n30 n18 n24 ${pmos} ${mir}
${prefix}7 n18 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}8 n25 n17 vss vss ${nmos} ${width}
${prefix}9 n26 n19 vss vss ${nmos} ${width}
${prefix}10 n27 n17 vss vss ${nmos} ${width}
${prefix}11 n23 n19 vss vss ${nmos} ${width}
${prefix}12 n31 n15 n25 vss ${nmos} ${width}
${prefix}13 n11 n15 n26 vss ${nmos} ${width}
${prefix}14 n17 n15 n27 vss ${nmos} ${width}
${prefix}15 n19 n15 n23 vss ${nmos} ${width}
${prefix}16 n32 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n32 vss ${nmos} ${width}
${prefix}18 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}19 n12 n13 vb3 vss ${nmos} ${width}
${prefix}20 n14 n10 n12 vss ${nmos} ${width}
${prefix}21 n13 n13 n12 vss ${nmos} ${width}
${prefix}22 n10 n10 n14 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n14 vss vss ${nmos} ${width}
${prefix}25 n13 n16 vin1 vin1 ${pmos} ${mir}
${prefix}26 n10 n16 vin1 vin1 ${pmos} ${mir}
${prefix}27 vb3 n16 vin1 vin1 ${pmos} ${mir}
${prefix}28 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}29 vout1 n29 vin1 vin1 ${pmos} ${mir}
${prefix}30 n29 n28 vin1 vin1 ${pmos} ${mir}
${prefix}31 n28 n28 vin1 vin1 ${pmos} ${mir}
${prefix}32 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}33 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}34 n20 n21 vin1 vin1 ${pmos} ${mir}
${prefix}35 n17 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}36 n29 n17 vss vss ${nmos} ${width}
${prefix}37 n28 n31 vss vss ${nmos} ${width}
${prefix}38 n22 vb5 vss vss ${nmos} ${width}
${prefix}39 n21 vb6 n22 vss ${nmos} ${width}
${prefix}40 n23 n20 n22 vss ${nmos} ${width}
${prefix}41 n20 n31 vss vss ${nmos} ${width}
${prefix}42 n17 n17 vss vss ${nmos} ${width}
${prefix}43 n17 n31 vss vss ${nmos} ${width}
C44 vout1 n30 1p
C45 vout1 n31 1p
C46 n31 n20 1p
R47 n30 vss 10k
R48 vout1 n30 10k
.ends sky_at_2466
