* Adapted from Analog Circuits SKY130. analogtobi_2953, clock. See docs/blocks.md.
.subckt blk_at_2953_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n9 vss n16 vss ${nmos} ${width}
${prefix}3 n10 n15 n16 vss ${nmos} ${width}
${prefix}4 n16 n12 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 vb1 n12 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n17 n13 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n13 vss vss ${nmos} ${width}
${prefix}16 n11 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vdd vdd ${pmos} ${mir}
R18 vdd n13 10k
R19 vdd n11 10k
${prefix}20 vin1 n18 n14 vss ${nmos} ${width}
${prefix}21 n14 n19 n15 vss ${nmos} ${width}
C22 n15 vout1 1p
C23 n14 vss 1p
${prefix}24 vss n7 n18 vss ${nmos} ${width}
${prefix}25 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n7 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}28 vss n8 n19 vss ${nmos} ${width}
${prefix}29 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n8 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_2953_clock
