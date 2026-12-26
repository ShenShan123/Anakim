* Adapted from Analog Circuits SKY130. analogtobi_2992, clock. See docs/blocks.md.
.subckt blk_at_2992_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n12 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n18 n10 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n18 vdd vdd ${pmos} ${mir}
R15 vdd n10 10k
${prefix}16 n17 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 n19 n11 vss ${nmos} ${width}
${prefix}21 n11 n20 n12 vss ${nmos} ${width}
C22 n12 vout1 1p
C23 n11 vss 1p
${prefix}24 vss n7 n19 vss ${nmos} ${width}
${prefix}25 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n7 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}28 vss n8 n20 vss ${nmos} ${width}
${prefix}29 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n8 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_2992_clock
