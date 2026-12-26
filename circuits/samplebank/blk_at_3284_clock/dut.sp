* Adapted from Analog Circuits SKY130. analogtobi_3284, clock. See docs/blocks.md.
.subckt blk_at_3284_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n15 n10 n14 ${pmos} ${mir}
${prefix}4 n11 vss n10 n14 ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
R12 vdd n9 10k
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 vin1 n17 n13 vss ${nmos} ${width}
${prefix}15 n14 n18 n15 vss ${nmos} ${width}
${prefix}16 n14 n17 vss vss ${nmos} ${width}
${prefix}17 n13 n18 vss vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 n13 1p
${prefix}20 vss n6 n17 vss ${nmos} ${width}
${prefix}21 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n6 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}24 vss n7 n18 vss ${nmos} ${width}
${prefix}25 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n7 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_3284_clock
