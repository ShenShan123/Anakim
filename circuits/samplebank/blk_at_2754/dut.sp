* Adapted from Analog Circuits SKY130. analogtobi_2754, core. See docs/blocks.md.
.subckt blk_at_2754 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n9 n10 n13 ${pmos} ${mir}
${prefix}4 n11 vss n10 n13 ${pmos} ${mir}
${prefix}5 n10 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n6 n7 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
R12 vdd n7 10k
${prefix}13 n14 n7 vss vss ${nmos} ${width}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}18 n8 vclk2 n9 vss ${nmos} ${width}
C19 n9 vout1 1p
C20 n8 vss 1p
.ends blk_at_2754
