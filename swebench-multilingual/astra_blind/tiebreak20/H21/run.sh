cat > /tmp/x.php <<'P'
<?php require '/testbed/vendor/autoload.php'; date_default_timezone_set('UTC');
use Carbon\{Carbon,CarbonImmutable,CarbonPeriod,CarbonPeriodImmutable,CarbonTimeZone,CarbonInterval};
$z=CarbonTimeZone::create('Australia/Melbourne');
function s($p){$o=[];foreach($p as $d)$o[]=$d->format('Y-m-d H:i e');return implode(' | ',$o);}
echo 'a ',CarbonPeriodImmutable::create('2024-01-01','2024-01-05',$z)->first()->timezone,"\n";
$t=['dates'=>fn()=>CarbonPeriod::create('2024-01-01','2024-01-03'),'zone first'=>fn()=>CarbonPeriod::create($z,'2024-01-01','2024-01-03'),'objects'=>fn()=>CarbonPeriod::create(Carbon::parse('2024-01-01'),Carbon::parse('2024-01-03'),$z),
'offset'=>fn()=>CarbonPeriod::create('2024-01-01T00:00:00+02:00','2024-01-03T00:00:00+02:00',$z),'interval'=>fn()=>CarbonPeriod::create('2024-01-01',CarbonInterval::days(2),'2024-01-05'),'count'=>fn()=>CarbonPeriod::create('2024-01-01',3),'iso'=>fn()=>CarbonPeriod::create('R2/2024-01-01/P1D')];
foreach($t as $k=>$f){try{echo "b $k: ",s($f()),"\n";}catch(\Throwable $e){echo "b $k: ",get_class($e),"\n";}}
P
php /tmp/x.php
