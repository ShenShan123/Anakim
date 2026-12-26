* Adapted from Analog Circuits SKY130. analogtobi_0775, core. See docs/blocks.md.
.subckt blk_at_0775 ib1 ib2 iout2 iout3 iout4 vdd vin1 vin2 vout1 vss
${prefix}1 ib2 ib2 n10 vdd ${pmos} ${mir}
${prefix}2 iout4 ib2 n11 vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 n12 vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 n13 vdd ${pmos} ${mir}
${prefix}5 vdd vin2 n13 vss ${nmos} ${width}
${prefix}6 iout3 vin2 n11 vss ${nmos} ${width}
${prefix}7 vdd vin1 n10 vss ${nmos} ${width}
${prefix}8 iout2 vin1 n12 vss ${nmos} ${width}
.ends blk_at_0775
