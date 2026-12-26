* Adapted from Analog Circuits SKY130. analogtobi_3215, core. See docs/blocks.md.
.subckt blk_at_3215 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n10 vss n9 vss ${nmos} ${width}
${prefix}4 n8 n13 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n15 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 vdd n14 10k
R13 n7 vss 10k
${prefix}14 n7 n7 n14 vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}16 n12 vclk2 n13 vss ${nmos} ${width}
${prefix}17 n12 vclk1 vss vss ${nmos} ${width}
${prefix}18 n11 vclk2 vss vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 n11 1p
.ends blk_at_3215
