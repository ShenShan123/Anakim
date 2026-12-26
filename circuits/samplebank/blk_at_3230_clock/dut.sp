* Adapted from Analog Circuits SKY130. analogtobi_3230, clock. See docs/blocks.md.
.subckt blk_at_3230_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n11 n16 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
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
.ends blk_at_3230_clock
