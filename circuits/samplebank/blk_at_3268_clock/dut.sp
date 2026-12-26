* Adapted from Analog Circuits SKY130. analogtobi_3268, clock. See docs/blocks.md.
.subckt blk_at_3268_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n18 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
R14 n10 n17 10k
R15 vdd n17 10k
R16 vdd n10 10k
${prefix}17 n17 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 vin1 n19 n14 vss ${nmos} ${width}
${prefix}20 n15 n20 n16 vss ${nmos} ${width}
${prefix}21 n15 n19 vss vss ${nmos} ${width}
${prefix}22 n14 n20 vss vss ${nmos} ${width}
C23 n16 vout1 1p
C24 n15 n14 1p
${prefix}25 vss n7 n19 vss ${nmos} ${width}
${prefix}26 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk1 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}29 vss n8 n20 vss ${nmos} ${width}
${prefix}30 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}31 n8 vclk2 vss vss ${nmos} ${width}
${prefix}32 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3268_clock
