* Adapted from Analog Circuits SKY130. analogtobi_3338, core. See docs/blocks.md.
.subckt blk_at_3338 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n7 n13 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n14 n9 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
R12 n6 vss 10k
R13 vdd n9 10k
${prefix}14 n9 n9 n6 vss ${nmos} ${width}
${prefix}15 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}16 n12 vclk2 n13 vss ${nmos} ${width}
${prefix}17 n12 vclk1 vss vss ${nmos} ${width}
${prefix}18 n11 vclk2 vss vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 n11 1p
.ends blk_at_3338
