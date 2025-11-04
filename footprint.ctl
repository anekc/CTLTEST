/*
 *We validate the item footprint doesn't exist in the table PRTFTP
 */
[select num.prtnum,
        prtftp.ftpcod
   from prtftp
   left
   join (select prtnum,
                prt_client_id
           from prtmst
          where wh_id_tmpl = '----'
            and prtnum = @prtnum
            and prt_client_id = '----') num
     on prtftp.prtnum = num.prtnum
    and prtftp.prt_client_id = num.prt_client_id
  where prtftp.prtnum = @prtnum
    and prtftp.ftpcod = @ftpcod
    and prtftp.prt_client_id = '----'
    and prtftp.wh_id = 'WMDTEST'] catch(-1403)
|
/*
 * If it doesn't exist then we create the item footprint
 */
if (@? != 0)
{
    /*
     * In case we don't specify a description for the footprint,we search for it 
     */
    [select prtdsc.lngdsc
       from prtmst
       join prtdsc
         on prtdsc.colval = prtmst.prtnum || '|NEC101|----'
      where prtmst.prtnum = @prtnum]
    |
    /*we create the item footprint*/
    create part footprint
     where wh_id = '----'
       and prt_client_id = '----'
       and ftpcod = @ftpcod
       and prtnum = @prtnum
       and caslvl = @caslvl
       and defftp_flg = @defftp_flg
       and lngdsc = @lngdsc catch(@?)
    |
    /*In case we have an error we create a log file to see what the problem is and solve it*/
    if (@? != 0)
    {
        write output file
         where filnam = 'prtftpSS1.log'
           and data = 'Error with the footprint ' || @ftpcod || ' of the item ' || @prtnum || ' on wh ' || @wh_id || ':' || @!
           and newline = 'Y'
           and mode = 'A'
           and path = '$LESDIR/log'
    }
    /*We create the first detail of the footprint for Eaches*/
    else
    {
        create part footprint detail for web
         where grswgt = @grswgt
           and netwgt = @netwgt
           and prtnum = @prtnum
           and prt_client_id = '----'
           and wid = @wid
           and hgt = @hgt
           and len = @len
           and pal_flg = @pal_flg
           and stk_flg = @stk_flg
           and rcv_flg = @rcv_flg
           and cas_flg = @cas_flg
           and pak_flg = 0
           and untqty = @untqty
           and defftp_flg = @defftp_flg
           and ftpcod = @ftpcod
           and uomcod = @uomcod
           and wh_id = '----'
           and thresh_pct = '100'
           and uomlvl = @uomlvl catch(@?)
        |
        /*In case we have an error we create a log file to see what the problem is and solve it*/
        if (@? != 0)
        {
            write output file
             where filnam = 'prtftpSS2.log'
               and data = 'Error with the footprint ' || @ftpcod || ' of the item ' || @prtnum || ' on wh ' || @wh_id || ':' || @!
               and newline = 'Y'
               and mode = 'A'
               and path = '$LESDIR/log'
        }
    }
}
/*
 * If the item footprint exists, then we add the rest of the details for Cases and Pallet
 */
else
{
    [select prtnum,
            ftpcod,
            uomcod
       from prtftp_dtl
      where prtnum = @prtnum
        and ftpcod = @ftpcod
        and prt_client_id = '----'
        and wh_id = '----'
        and uomcod = @uomcod] catch(-1403)
    |
    if (@? != 0)
    {
        create part footprint detail for web
         where grswgt = @grswgt
           and netwgt = @netwgt
           and prtnum = @prtnum
           and prt_client_id = '----'
           and wid = @wid
           and hgt = @hgt
           and len = @len
           and pal_flg = @pal_flg
           and stk_flg = @stk_flg
           and rcv_flg = @rcv_flg
           and cas_flg = @cas_flg
           and pak_flg = 0
           and untqty = @untqty
           and defftp_flg = @defftp_flg
           and ftpcod = @ftpcod
           and uomcod = @uomcod
           and wh_id = '----'
           and thresh_pct = '100'
           and uomlvl = @uomlvl catch(@?)
        |
        /*In case we have an error we create a log file to see what the problem is and solve it*/
        if (@? != 0)
        {
            write output file
             where filnam = 'prtftpSS3.log'
               and data = 'Error with the footprint ' || @ftpcod || ' of the item ' || @prtnum || ' on wh ' || @wh_id || ':' || @!
               and newline = 'Y'
               and mode = 'A'
               and path = '$LESDIR/log'
        }
    }
};
