@IsTest
private class RiverMileMarkerMapControllerTest {
    @TestSetup
    static void createData() {
        Waterway__c waterway = new Waterway__c(
            Name = 'Test River',
            Active__c = true,
            External_Key__c = 'TEST-WATERWAY',
            Source_Name__c = 'TEST',
            Source__c = 'Unit Test',
            Waterway_Code__c = 'TR',
            Waterway_Number__c = '1'
        );
        Database.insert(waterway, AccessLevel.SYSTEM_MODE);

        List<River_Mile_Marker__c> markers = new List<River_Mile_Marker__c>();
        for (Integer mile = 1; mile <= 3; mile++) {
            Double latitude = 30 + (Double.valueOf(String.valueOf(mile)) / 100);
            Double longitude = -88 - (Double.valueOf(String.valueOf(mile)) / 100);
            markers.add(new River_Mile_Marker__c(
                External_Key__c = 'TEST-MARKER-' + mile,
                Waterway__c = waterway.Id,
                Mile__c = String.valueOf(mile),
                Location__Latitude__s = latitude,
                Location__Longitude__s = longitude,
                Source_Object_ID__c = String.valueOf(mile),
                Source__c = 'Unit Test',
                Source_River_Name__c = 'TEST',
                Source_Latitude__c = latitude,
                Source_Longitude__c = longitude,
                Data_Quality_Status__c = 'Valid',
                Last_Synchronized__c = System.now()
            ));
        }
        Database.insert(markers, AccessLevel.SYSTEM_MODE);
    }

    @IsTest
    static void returnsWaterwaysAndFilteredMarkers() {
        Id waterwayId = [SELECT Id FROM Waterway__c WHERE External_Key__c = 'TEST-WATERWAY'].Id;

        Test.startTest();
        List<RiverMileMarkerMapController.WaterwayOption> waterways = RiverMileMarkerMapController.getWaterways();
        RiverMileMarkerMapController.MarkerResponse response =
            RiverMileMarkerMapController.getMarkers(waterwayId, '1', '2');
        Test.stopTest();

        System.assertEquals(1, waterways.size());
        System.assertEquals('Test River [TEST] (3)', waterways[0].label);
        System.assertEquals(2, response.totalMatchingCount);
        System.assertEquals(2, response.markers.size());
        System.assertEquals(false, response.truncated);
        System.assertEquals('1', response.markers[0].mile);
        System.assertEquals('Mile 1', response.markers[0].displayLabel);
        System.assertEquals('2', response.markers[1].mile);
    }

    @IsTest
    static void rejectsInvalidRange() {
        Id waterwayId = [SELECT Id FROM Waterway__c WHERE External_Key__c = 'TEST-WATERWAY'].Id;
        Boolean thrown = false;
        try {
            RiverMileMarkerMapController.getMarkers(waterwayId, '3', '1');
        } catch (AuraHandledException expected) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an invalid range to be rejected.');
    }
}
