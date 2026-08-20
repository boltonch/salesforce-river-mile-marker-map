public with sharing class RiverMileMarkerMapController {
    @TestVisible
    private static final Integer MAX_MARKERS = 100;

    public class WaterwayOption {
        @AuraEnabled public Id value { get; set; }
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String waterwayName { get; set; }
        @AuraEnabled public String sourceName { get; set; }
        @AuraEnabled public Integer markerCount { get; set; }
    }

    public class MarkerPoint {
        @AuraEnabled public Id recordId { get; set; }
        @AuraEnabled public String mile { get; set; }
        @AuraEnabled public String displayLabel { get; set; }
        @AuraEnabled public String waterwayName { get; set; }
        @AuraEnabled public Double latitude { get; set; }
        @AuraEnabled public Double longitude { get; set; }
    }

    public class MarkerResponse {
        @AuraEnabled public List<MarkerPoint> markers { get; set; }
        @AuraEnabled public Integer totalMatchingCount { get; set; }
        @AuraEnabled public Boolean truncated { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static List<WaterwayOption> getWaterways() {
        List<WaterwayOption> options = new List<WaterwayOption>();
        for (AggregateResult row : [
            SELECT Waterway__c waterwayId, Waterway__r.Name waterwayName,
                Waterway__r.Source_Name__c sourceName, COUNT(Id) markerCount
            FROM River_Mile_Marker__c
            WHERE Data_Quality_Status__c = 'Valid'
                AND Location__Latitude__s != null
                AND Location__Longitude__s != null
            GROUP BY Waterway__c, Waterway__r.Name, Waterway__r.Source_Name__c
            ORDER BY Waterway__r.Name
        ]) {
            WaterwayOption option = new WaterwayOption();
            option.value = (Id) row.get('waterwayId');
            option.waterwayName = (String) row.get('waterwayName');
            option.sourceName = (String) row.get('sourceName');
            option.markerCount = Integer.valueOf(String.valueOf(row.get('markerCount')));
            option.label = option.waterwayName + ' [' + option.sourceName + '] (' + option.markerCount + ')';
            options.add(option);
        }
        return options;
    }

    @AuraEnabled(cacheable=true)
    public static MarkerResponse getMarkers(Id waterwayId, String startMile, String endMile) {
        if (waterwayId == null) {
            throw handledException('Select a Waterway before loading the map.');
        }

        Decimal startValue = parseOptionalMile(startMile, 'Starting Mile');
        Decimal endValue = parseOptionalMile(endMile, 'Ending Mile');
        if (startValue != null && endValue != null && startValue > endValue) {
            throw handledException('Starting Mile cannot be greater than Ending Mile.');
        }

        List<River_Mile_Marker__c> candidates = [
            SELECT Id, Mile__c, Mile_Sort_Value__c, Display_Label__c, Waterway__r.Name,
                Location__Latitude__s, Location__Longitude__s
            FROM River_Mile_Marker__c
            WHERE Waterway__c = :waterwayId
                AND Data_Quality_Status__c = 'Valid'
                AND Location__Latitude__s != null
                AND Location__Longitude__s != null
            ORDER BY Mile_Sort_Value__c, Id
            LIMIT 50000
        ];

        MarkerResponse response = new MarkerResponse();
        response.markers = new List<MarkerPoint>();
        response.totalMatchingCount = 0;

        for (River_Mile_Marker__c candidate : candidates) {
            if (startValue != null && candidate.Mile_Sort_Value__c < startValue) {
                continue;
            }
            if (endValue != null && candidate.Mile_Sort_Value__c > endValue) {
                continue;
            }

            response.totalMatchingCount++;
            if (response.markers.size() < MAX_MARKERS) {
                MarkerPoint point = new MarkerPoint();
                point.recordId = candidate.Id;
                point.mile = candidate.Mile__c;
                point.displayLabel = candidate.Display_Label__c;
                point.waterwayName = candidate.Waterway__r.Name;
                point.latitude = candidate.Location__Latitude__s;
                point.longitude = candidate.Location__Longitude__s;
                response.markers.add(point);
            }
        }

        response.truncated = response.totalMatchingCount > MAX_MARKERS;
        return response;
    }

    private static Decimal parseOptionalMile(String value, String fieldLabel) {
        if (String.isBlank(value)) {
            return null;
        }
        try {
            return Decimal.valueOf(value.trim());
        } catch (Exception ignored) {
            throw handledException(fieldLabel + ' must be a valid number.');
        }
    }

    private static AuraHandledException handledException(String message) {
        AuraHandledException error = new AuraHandledException(message);
        error.setMessage(message);
        return error;
    }
}
